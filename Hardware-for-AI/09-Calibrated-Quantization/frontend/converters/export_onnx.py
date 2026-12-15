from __future__ import annotations

import os
from pathlib import Path

import torch


def export_to_onnx(
    model: torch.nn.Module,
    dummy_input: torch.Tensor,
    output_path: str,
    opset_version: int = 14,
    simplify_model: bool = False,
) -> None:
    """
    Export a PyTorch model to ONNX.

    For this homework we intentionally disable onnx-simplifier because
    on macOS it can cause segmentation faults after evaluation. The exported
    ONNX graph still keeps the fake-quantization operators such as Div,
    Round, Clip, and Mul, which is useful for HW9 analysis.
    """

    output_path = str(output_path)
    Path(os.path.dirname(output_path) or ".").mkdir(parents=True, exist_ok=True)

    model = model.cpu().eval()
    dummy_input = dummy_input.detach().cpu()

    with torch.no_grad():
        torch.onnx.export(
            model,
            dummy_input,
            output_path,
            export_params=True,
            opset_version=opset_version,
            do_constant_folding=False,
            input_names=["input"],
            output_names=["output"],
            dynamic_axes=None,
            dynamo=False,
        )

    print(f"Exported ONNX model to {output_path}")
