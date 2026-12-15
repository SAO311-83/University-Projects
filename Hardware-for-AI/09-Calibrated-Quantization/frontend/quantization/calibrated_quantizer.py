from __future__ import annotations

import csv
import json
from pathlib import Path
from typing import Any, Dict, Iterable, Optional

import torch
import torch.nn as nn
import torch.nn.functional as F


EPS = 1e-8


def _quant_bounds(num_bits: int, signed: bool) -> tuple[int, int]:
    if signed:
        q_min = -(2 ** (num_bits - 1))
        q_max = 2 ** (num_bits - 1) - 1
    else:
        q_min = 0
        q_max = 2 ** num_bits - 1
    return q_min, q_max


class MinMaxObserver(nn.Module):
    """
    Collects the minimum and maximum values of activation tensors during
    the calibration phase.
    """

    def __init__(self) -> None:
        super().__init__()
        self.register_buffer("min_val", torch.tensor(float("inf")))
        self.register_buffer("max_val", torch.tensor(float("-inf")))
        self.enabled = True

    def forward(self, x: torch.Tensor) -> torch.Tensor:
        if self.enabled:
            self.min_val.copy_(torch.minimum(self.min_val, x.detach().min()))
            self.max_val.copy_(torch.maximum(self.max_val, x.detach().max()))
        return x

    def reset(self) -> None:
        self.min_val.fill_(float("inf"))
        self.max_val.fill_(float("-inf"))

    def disable(self) -> None:
        self.enabled = False

    def enable(self) -> None:
        self.enabled = True


def calc_activation_qparams(
    x_min: torch.Tensor,
    x_max: torch.Tensor,
    num_bits: int = 8,
    eps: float = EPS,
) -> tuple[torch.Tensor, torch.Tensor, int, int]:
    """
    Asymmetric activation quantization:
        scale = (x_max - x_min) / (q_max - q_min)
        zero_point = round(q_min - x_min / scale)

    Activations use an unsigned integer range by default.
    """

    q_min, q_max = _quant_bounds(num_bits, signed=False)

    scale = (x_max - x_min) / float(q_max - q_min)
    scale = torch.clamp(scale, min=eps)

    zero_point = torch.round(torch.tensor(float(q_min), device=x_min.device) - x_min / scale)
    zero_point = torch.clamp(zero_point, q_min, q_max)

    return scale, zero_point, q_min, q_max


def calc_weight_scale(
    weight: torch.Tensor,
    num_bits: int = 8,
    per_channel: bool = False,
    eps: float = EPS,
) -> torch.Tensor:
    """
    Symmetric weight quantization:
        scale = max(abs(weight)) / q_max
        zero_point = 0

    For per-channel quantization, the scale is computed along the output
    channel dimension, which is dimension 0 for both Conv2d and Linear.
    """

    _, q_max = _quant_bounds(num_bits, signed=True)

    if per_channel:
        reduce_dims = tuple(range(1, weight.ndim))
        max_abs = weight.detach().abs().amax(dim=reduce_dims, keepdim=True)
    else:
        max_abs = weight.detach().abs().max()

    scale = max_abs / float(q_max)
    scale = torch.clamp(scale, min=eps)

    return scale


def fake_quant_dequant(
    x: torch.Tensor,
    scale: torch.Tensor,
    zero_point: torch.Tensor,
    q_min: int,
    q_max: int,
) -> torch.Tensor:
    """
    Uniform fake quantization:
        q = clamp(round(x / scale) + zero_point, q_min, q_max)
        y = (q - zero_point) * scale

    The returned tensor is still float, but it includes quantization error.
    """

    q = torch.round(x / scale + zero_point)
    q = torch.clamp(q, q_min, q_max)
    y = (q - zero_point) * scale
    return y


class QuantConv2d(nn.Module):
    """
    Wrapper for nn.Conv2d.

    During calibration:
      - activation observer collects input activation range
      - weights are fake-quantized

    After calibration:
      - input activation is fake-quantized using fixed qparams
      - weights are fake-quantized using fixed qparams
      - convolution is executed in float
    """

    def __init__(
        self,
        conv: nn.Conv2d,
        weight_bits: int = 8,
        activation_bits: int = 8,
        per_channel_weights: bool = False,
    ) -> None:
        super().__init__()

        self.weight_bits = weight_bits
        self.activation_bits = activation_bits
        self.per_channel_weights = per_channel_weights

        self.stride = conv.stride
        self.padding = conv.padding
        self.dilation = conv.dilation
        self.groups = conv.groups

        self.weight = nn.Parameter(conv.weight.detach().clone(), requires_grad=False)

        if conv.bias is not None:
            self.bias = nn.Parameter(conv.bias.detach().clone(), requires_grad=False)
        else:
            self.bias = None

        weight_scale = calc_weight_scale(
            self.weight,
            num_bits=weight_bits,
            per_channel=per_channel_weights,
        )

        self.register_buffer("weight_scale", weight_scale.clone())
        self.register_buffer("weight_zero_point", torch.zeros_like(weight_scale))

        self.activation_observer = MinMaxObserver()

        self.register_buffer("activation_min", torch.tensor(0.0))
        self.register_buffer("activation_max", torch.tensor(0.0))
        self.register_buffer("activation_scale", torch.tensor(1.0))
        self.register_buffer("activation_zero_point", torch.tensor(0.0))

        self.calibrating = True
        self.activation_quant_enabled = False

    def _fake_quant_weight(self) -> torch.Tensor:
        q_min, q_max = _quant_bounds(self.weight_bits, signed=True)
        return fake_quant_dequant(
            self.weight,
            self.weight_scale,
            self.weight_zero_point,
            q_min,
            q_max,
        )

    def _fake_quant_activation(self, x: torch.Tensor) -> torch.Tensor:
        q_min, q_max = _quant_bounds(self.activation_bits, signed=False)
        return fake_quant_dequant(
            x,
            self.activation_scale,
            self.activation_zero_point,
            q_min,
            q_max,
        )

    def freeze_activation_qparams(self) -> None:
        self.activation_min.copy_(self.activation_observer.min_val)
        self.activation_max.copy_(self.activation_observer.max_val)

        scale, zero_point, _, _ = calc_activation_qparams(
            self.activation_min,
            self.activation_max,
            num_bits=self.activation_bits,
        )

        self.activation_scale.copy_(scale)
        self.activation_zero_point.copy_(zero_point)

        self.activation_observer.disable()
        self.calibrating = False
        self.activation_quant_enabled = True

    def forward(self, x: torch.Tensor) -> torch.Tensor:
        if self.calibrating:
            x = self.activation_observer(x)
        elif self.activation_quant_enabled:
            x = self._fake_quant_activation(x)

        w_hat = self._fake_quant_weight()

        return F.conv2d(
            x,
            w_hat,
            self.bias,
            stride=self.stride,
            padding=self.padding,
            dilation=self.dilation,
            groups=self.groups,
        )


class QuantLinear(nn.Module):
    """
    Wrapper for nn.Linear.
    """

    def __init__(
        self,
        linear: nn.Linear,
        weight_bits: int = 8,
        activation_bits: int = 8,
        per_channel_weights: bool = False,
    ) -> None:
        super().__init__()

        self.weight_bits = weight_bits
        self.activation_bits = activation_bits
        self.per_channel_weights = per_channel_weights

        self.weight = nn.Parameter(linear.weight.detach().clone(), requires_grad=False)

        if linear.bias is not None:
            self.bias = nn.Parameter(linear.bias.detach().clone(), requires_grad=False)
        else:
            self.bias = None

        weight_scale = calc_weight_scale(
            self.weight,
            num_bits=weight_bits,
            per_channel=per_channel_weights,
        )

        self.register_buffer("weight_scale", weight_scale.clone())
        self.register_buffer("weight_zero_point", torch.zeros_like(weight_scale))

        self.activation_observer = MinMaxObserver()

        self.register_buffer("activation_min", torch.tensor(0.0))
        self.register_buffer("activation_max", torch.tensor(0.0))
        self.register_buffer("activation_scale", torch.tensor(1.0))
        self.register_buffer("activation_zero_point", torch.tensor(0.0))

        self.calibrating = True
        self.activation_quant_enabled = False

    def _fake_quant_weight(self) -> torch.Tensor:
        q_min, q_max = _quant_bounds(self.weight_bits, signed=True)
        return fake_quant_dequant(
            self.weight,
            self.weight_scale,
            self.weight_zero_point,
            q_min,
            q_max,
        )

    def _fake_quant_activation(self, x: torch.Tensor) -> torch.Tensor:
        q_min, q_max = _quant_bounds(self.activation_bits, signed=False)
        return fake_quant_dequant(
            x,
            self.activation_scale,
            self.activation_zero_point,
            q_min,
            q_max,
        )

    def freeze_activation_qparams(self) -> None:
        self.activation_min.copy_(self.activation_observer.min_val)
        self.activation_max.copy_(self.activation_observer.max_val)

        scale, zero_point, _, _ = calc_activation_qparams(
            self.activation_min,
            self.activation_max,
            num_bits=self.activation_bits,
        )

        self.activation_scale.copy_(scale)
        self.activation_zero_point.copy_(zero_point)

        self.activation_observer.disable()
        self.calibrating = False
        self.activation_quant_enabled = True

    def forward(self, x: torch.Tensor) -> torch.Tensor:
        if self.calibrating:
            x = self.activation_observer(x)
        elif self.activation_quant_enabled:
            x = self._fake_quant_activation(x)

        w_hat = self._fake_quant_weight()

        return F.linear(x, w_hat, self.bias)


def _get_input_from_batch(batch: Any) -> torch.Tensor:
    if isinstance(batch, (tuple, list)):
        return batch[0]
    if isinstance(batch, dict):
        if "input" in batch:
            return batch["input"]
        if "inputs" in batch:
            return batch["inputs"]
        if "x" in batch:
            return batch["x"]
    return batch


def _target_layer_paths(model: nn.Module) -> list[str]:
    paths: list[str] = []
    for name, module in model.named_modules():
        if name == "":
            continue
        if isinstance(module, (nn.Conv2d, nn.Linear)):
            paths.append(name)
    return paths


def _is_excluded(name: str, exclude_layers: Optional[Iterable[str]]) -> bool:
    if not exclude_layers:
        return False

    for item in exclude_layers:
        item = item.strip()
        if not item:
            continue
        if name == item or name.endswith(item):
            return True

    return False


def _replace_modules_recursive(
    module: nn.Module,
    prefix: str,
    target_paths: set[str],
    weight_bits: int,
    activation_bits: int,
    per_channel_weights: bool,
) -> None:
    for child_name, child in list(module.named_children()):
        full_name = f"{prefix}.{child_name}" if prefix else child_name

        if full_name in target_paths and isinstance(child, nn.Conv2d):
            setattr(
                module,
                child_name,
                QuantConv2d(
                    child,
                    weight_bits=weight_bits,
                    activation_bits=activation_bits,
                    per_channel_weights=per_channel_weights,
                ),
            )

        elif full_name in target_paths and isinstance(child, nn.Linear):
            setattr(
                module,
                child_name,
                QuantLinear(
                    child,
                    weight_bits=weight_bits,
                    activation_bits=activation_bits,
                    per_channel_weights=per_channel_weights,
                ),
            )

        else:
            _replace_modules_recursive(
                child,
                full_name,
                target_paths,
                weight_bits,
                activation_bits,
                per_channel_weights,
            )


def calibrate_model(
    model: nn.Module,
    calibration_loader: torch.utils.data.DataLoader,
    num_calibration_batches: int = 10,
    device: Optional[torch.device] = None,
) -> None:
    """
    Run a few batches through the model to collect activation ranges.
    """

    model.eval()

    if device is None:
        device = next(model.parameters()).device

    with torch.no_grad():
        for batch_idx, batch in enumerate(calibration_loader):
            if batch_idx >= num_calibration_batches:
                break

            inputs = _get_input_from_batch(batch).to(device)
            _ = model(inputs)


def freeze_all_quantizers(model: nn.Module) -> None:
    for module in model.modules():
        if isinstance(module, (QuantConv2d, QuantLinear)):
            module.freeze_activation_qparams()


def get_activation_ranges(model: nn.Module) -> Dict[str, Dict[str, float]]:
    ranges: Dict[str, Dict[str, float]] = {}

    for name, module in model.named_modules():
        if isinstance(module, (QuantConv2d, QuantLinear)):
            ranges[name] = {
                "activation_min": float(module.activation_min.detach().cpu()),
                "activation_max": float(module.activation_max.detach().cpu()),
                "activation_scale": float(module.activation_scale.detach().cpu()),
                "activation_zero_point": float(module.activation_zero_point.detach().cpu()),
                "weight_scale_min": float(module.weight_scale.detach().cpu().min()),
                "weight_scale_max": float(module.weight_scale.detach().cpu().max()),
            }

    return ranges


def save_activation_ranges(model: nn.Module, output_path: str | Path) -> None:
    output_path = Path(output_path)
    output_path.parent.mkdir(parents=True, exist_ok=True)

    ranges = get_activation_ranges(model)

    if output_path.suffix.lower() == ".csv":
        with output_path.open("w", newline="") as f:
            fieldnames = [
                "layer",
                "activation_min",
                "activation_max",
                "activation_scale",
                "activation_zero_point",
                "weight_scale_min",
                "weight_scale_max",
            ]
            writer = csv.DictWriter(f, fieldnames=fieldnames)
            writer.writeheader()

            for layer, values in ranges.items():
                row = {"layer": layer}
                row.update(values)
                writer.writerow(row)

    else:
        with output_path.open("w") as f:
            json.dump(ranges, f, indent=2)


def add_calibrated_quantization(
    model: nn.Module,
    calibration_loader: torch.utils.data.DataLoader,
    weight_bits: int = 8,
    activation_bits: int = 8,
    quantize_first_layer: bool = False,
    quantize_last_layer: bool = True,
    per_channel_weights: bool = False,
    num_calibration_batches: int = 10,
    exclude_layers: Optional[list[str]] = None,
    save_ranges_path: Optional[str | Path] = None,
) -> nn.Module:
    """
    Replace Conv2d and Linear layers with calibrated fake-quantized wrappers,
    run calibration, freeze qparams, and return the modified model.
    """

    model.eval()

    all_targets = _target_layer_paths(model)

    selected_targets = list(all_targets)

    if selected_targets and not quantize_first_layer:
        selected_targets = selected_targets[1:]

    if selected_targets and not quantize_last_layer:
        selected_targets = selected_targets[:-1]

    selected_targets = [
        name for name in selected_targets
        if not _is_excluded(name, exclude_layers)
    ]

    _replace_modules_recursive(
        model,
        prefix="",
        target_paths=set(selected_targets),
        weight_bits=weight_bits,
        activation_bits=activation_bits,
        per_channel_weights=per_channel_weights,
    )

    device = next(model.parameters()).device

    calibrate_model(
        model,
        calibration_loader,
        num_calibration_batches=num_calibration_batches,
        device=device,
    )

    freeze_all_quantizers(model)

    if save_ranges_path is not None:
        save_activation_ranges(model, save_ranges_path)

    return model
