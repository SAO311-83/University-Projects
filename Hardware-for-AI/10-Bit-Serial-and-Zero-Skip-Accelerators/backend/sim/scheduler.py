import numpy as np


class LinearScheduler:
    """Tile an integer matrix multiplication onto the 32x32 accelerator."""

    def __init__(self, driver, max_input_size=32, max_pes=32):
        self.driver = driver
        self.max_input_size = max_input_size
        self.max_pes = max_pes

    async def forward_integer(
        self,
        encoded_input,
        quantized_weight,
        input_zero_point=0,
        accumulator_bias=None,
    ):
        """
        Compute (encoded_input - input_zero_point) @ quantized_weight.T.

        encoded_input is uint8 data in hardware memory format. quantized_weight
        is signed int8 with PyTorch Linear layout [out_features, in_features].
        accumulator_bias, when present, is an int32 value per output feature.
        """

        encoded_input = np.asarray(encoded_input, dtype=np.uint8)
        quantized_weight = np.asarray(quantized_weight, dtype=np.int8)

        if encoded_input.ndim < 1:
            raise ValueError("encoded_input must have at least one dimension")
        if quantized_weight.ndim != 2:
            raise ValueError("quantized_weight must have shape [out, in]")

        out_features, in_features = quantized_weight.shape
        if encoded_input.shape[-1] != in_features:
            raise ValueError("input and weight feature dimensions do not match")

        if accumulator_bias is None:
            accumulator_bias = np.zeros(out_features, dtype=np.int32)
        else:
            accumulator_bias = np.asarray(
                accumulator_bias, dtype=np.int32
            ).reshape(-1)
            if accumulator_bias.size != out_features:
                raise ValueError("accumulator_bias must have one value per output")

        leading_shape = encoded_input.shape[:-1]
        flat_input = encoded_input.reshape(-1, in_features)
        flat_output = np.empty(
            (flat_input.shape[0], out_features), dtype=np.int32
        )

        for row_index, row in enumerate(flat_input):
            for output_base in range(0, out_features, self.max_pes):
                output_count = min(self.max_pes, out_features - output_base)
                output_slice = slice(output_base, output_base + output_count)

                await self.driver.write_bias(accumulator_bias[output_slice])

                for input_base in range(0, in_features, self.max_input_size):
                    input_count = min(
                        self.max_input_size, in_features - input_base
                    )
                    input_slice = slice(input_base, input_base + input_count)
                    await self.driver.run_tile(
                        row[input_slice],
                        quantized_weight[output_slice, input_slice],
                        input_zero_point,
                    )

                flat_output[row_index, output_slice] = (
                    await self.driver.read_output(output_count)
                )

        return flat_output.reshape(*leading_shape, out_features)


class QuantLinearScheduler:
    """Run the provided LSQ+ QuantLinear layer on the integer accelerator."""

    def __init__(self, layer, driver, max_input_size=32, max_pes=32):
        self.layer = layer
        self.integer_scheduler = LinearScheduler(
            driver,
            max_input_size=max_input_size,
            max_pes=max_pes,
        )

    def _validate_layer(self):
        required = ("weight", "qw", "qact", "qunatized_input", "qunatized_weight")
        missing = [name for name in required if not hasattr(self.layer, name)]
        if missing:
            raise TypeError(f"layer is missing QuantLinear attributes: {missing}")
        if self.layer.training:
            raise RuntimeError(
                "QuantLinear must be in eval mode before hardware simulation"
            )
        if int(self.layer.w_bit) > 8 or int(self.layer.a_bit) > 8:
            raise ValueError("the current accelerator supports at most 8-bit data")

    async def forward(self, input_tensor):
        import torch

        self._validate_layer()

        with torch.no_grad():
            quantized_input = self.layer.qunatized_input(input_tensor)
            quantized_weight = self.layer.qunatized_weight()

        input_integer = torch.round(quantized_input).to(torch.int16)
        if self.layer.qact.all_positive:
            if torch.any((input_integer < 0) | (input_integer > 255)):
                raise ValueError("unsigned activation is outside uint8 range")
            input_zero_point = 0
            encoded_input = input_integer.to(torch.uint8)
        else:
            if torch.any((input_integer < -128) | (input_integer > 127)):
                raise ValueError("signed activation is outside int8 range")
            input_zero_point = 128
            encoded_input = (input_integer + input_zero_point).to(torch.uint8)

        weight_integer = torch.round(quantized_weight).to(torch.int16)
        if torch.any((weight_integer < -128) | (weight_integer > 127)):
            raise ValueError("quantized weight is outside int8 range")

        integer_output = await self.integer_scheduler.forward_integer(
            encoded_input.detach().cpu().numpy(),
            weight_integer.to(torch.int8).detach().cpu().numpy(),
            input_zero_point=input_zero_point,
        )
        self.last_integer_output = integer_output.copy()

        output = torch.from_numpy(integer_output).to(
            device=input_tensor.device,
            dtype=input_tensor.dtype,
        )

        weight_scale = self.layer.qw.s.detach().abs().clamp(min=1e-12)
        if weight_scale.numel() == 1:
            weight_scale = weight_scale.expand(self.layer.out_features)
        weight_scale = weight_scale.reshape(-1)
        activation_scale = self.layer.qact.s.detach().abs().clamp(min=1e-12)

        weight_sum = weight_integer.to(
            device=input_tensor.device,
            dtype=input_tensor.dtype,
        ).sum(dim=1)
        weight_scale = weight_scale.to(
            device=input_tensor.device,
            dtype=input_tensor.dtype,
        )
        beta = self.layer.qact.beta.detach().to(
            device=input_tensor.device,
            dtype=input_tensor.dtype,
        )

        alpha = activation_scale.to(
            device=input_tensor.device,
            dtype=input_tensor.dtype,
        ) * weight_scale
        offset = beta * weight_scale * weight_sum
        if self.layer.bias is not None:
            offset = offset + self.layer.bias.detach().to(
                device=input_tensor.device,
                dtype=input_tensor.dtype,
            )

        return output * alpha + offset


def _pair(value, name):
    if isinstance(value, (tuple, list)):
        if len(value) != 2:
            raise ValueError(f"{name} must contain two values")
        return int(value[0]), int(value[1])
    return int(value), int(value)


class Conv2dScheduler:
    """Lower an integer NCHW convolution to tiled matrix-vector operations."""

    def __init__(self, driver, max_input_size=32, max_pes=32):
        self.linear_scheduler = LinearScheduler(
            driver,
            max_input_size=max_input_size,
            max_pes=max_pes,
        )

    async def forward_integer(
        self,
        encoded_input,
        quantized_weight,
        input_zero_point=0,
        stride=1,
        padding=0,
        dilation=1,
        groups=1,
    ):
        """
        Compute a PyTorch-layout Conv2d with zero padding in the quantized domain.

        Activations use uint8 hardware encoding; weights use signed int8. Padding
        is filled with input_zero_point so its centered integer value is zero.
        """

        encoded_input = np.asarray(encoded_input, dtype=np.uint8)
        quantized_weight = np.asarray(quantized_weight, dtype=np.int8)
        if encoded_input.ndim != 4:
            raise ValueError("encoded_input must have shape [N, Cin, H, W]")
        if quantized_weight.ndim != 4:
            raise ValueError(
                "quantized_weight must have shape [Cout, Cin/groups, Kh, Kw]"
            )
        if groups < 1:
            raise ValueError("groups must be positive")

        batch, input_channels, input_height, input_width = encoded_input.shape
        output_channels, channels_per_group, kernel_height, kernel_width = (
            quantized_weight.shape
        )
        if input_channels != channels_per_group * groups:
            raise ValueError("input channels do not match weight shape and groups")
        if output_channels % groups:
            raise ValueError("output channels must be divisible by groups")

        stride_height, stride_width = _pair(stride, "stride")
        pad_height, pad_width = _pair(padding, "padding")
        dilation_height, dilation_width = _pair(dilation, "dilation")
        if min(stride_height, stride_width, dilation_height, dilation_width) < 1:
            raise ValueError("stride and dilation must be positive")
        if min(pad_height, pad_width) < 0:
            raise ValueError("padding must be non-negative")

        output_height = (
            input_height
            + 2 * pad_height
            - dilation_height * (kernel_height - 1)
            - 1
        ) // stride_height + 1
        output_width = (
            input_width
            + 2 * pad_width
            - dilation_width * (kernel_width - 1)
            - 1
        ) // stride_width + 1
        if output_height < 1 or output_width < 1:
            raise ValueError("kernel configuration produces an empty output")

        padded = np.pad(
            encoded_input,
            (
                (0, 0),
                (0, 0),
                (pad_height, pad_height),
                (pad_width, pad_width),
            ),
            mode="constant",
            constant_values=int(input_zero_point),
        )
        output = np.empty(
            (batch, output_channels, output_height, output_width),
            dtype=np.int32,
        )
        outputs_per_group = output_channels // groups

        for group in range(groups):
            input_base = group * channels_per_group
            output_base = group * outputs_per_group
            group_weight = quantized_weight[
                output_base : output_base + outputs_per_group
            ].reshape(outputs_per_group, -1)

            patches = np.empty(
                (
                    batch * output_height * output_width,
                    channels_per_group * kernel_height * kernel_width,
                ),
                dtype=np.uint8,
            )
            patch_index = 0
            for batch_index in range(batch):
                for output_row in range(output_height):
                    input_row = output_row * stride_height
                    row_indices = (
                        input_row
                        + np.arange(kernel_height, dtype=np.int64)
                        * dilation_height
                    )
                    for output_column in range(output_width):
                        input_column = output_column * stride_width
                        column_indices = (
                            input_column
                            + np.arange(kernel_width, dtype=np.int64)
                            * dilation_width
                        )
                        patch = padded[
                            batch_index,
                            input_base : input_base + channels_per_group,
                        ][:, row_indices[:, None], column_indices]
                        patches[patch_index] = patch.reshape(-1)
                        patch_index += 1

            group_output = await self.linear_scheduler.forward_integer(
                patches,
                group_weight,
                input_zero_point=input_zero_point,
            )
            group_output = group_output.reshape(
                batch, output_height, output_width, outputs_per_group
            )
            output[
                :, output_base : output_base + outputs_per_group
            ] = group_output.transpose(0, 3, 1, 2)

        return output


class QuantConv2dScheduler:
    """Run the provided LSQ+ QuantConv2d layer on the integer accelerator."""

    def __init__(self, layer, driver, max_input_size=32, max_pes=32):
        self.layer = layer
        self.integer_scheduler = Conv2dScheduler(
            driver,
            max_input_size=max_input_size,
            max_pes=max_pes,
        )

    def _validate_layer(self):
        required = (
            "weight",
            "qw",
            "qact",
            "qunatized_input",
            "qunatized_weight",
        )
        missing = [name for name in required if not hasattr(self.layer, name)]
        if missing:
            raise TypeError(f"layer is missing QuantConv2d attributes: {missing}")
        if self.layer.training:
            raise RuntimeError(
                "QuantConv2d must be in eval mode before hardware simulation"
            )
        if self.layer.padding_mode != "zeros":
            raise ValueError("only zero padding is supported")
        if int(self.layer.w_bit) > 8 or int(self.layer.a_bit) > 8:
            raise ValueError("the current accelerator supports at most 8-bit data")

    async def forward(self, input_tensor):
        import torch
        import torch.nn.functional as F

        self._validate_layer()
        if input_tensor.ndim != 4:
            raise ValueError("QuantConv2d input must have shape [N, Cin, H, W]")

        with torch.no_grad():
            quantized_input = self.layer.qunatized_input(input_tensor)
            quantized_weight = self.layer.qunatized_weight()

        input_integer = torch.round(quantized_input).to(torch.int16)
        if self.layer.qact.all_positive:
            if torch.any((input_integer < 0) | (input_integer > 255)):
                raise ValueError("unsigned activation is outside uint8 range")
            input_zero_point = 0
            encoded_input = input_integer.to(torch.uint8)
        else:
            if torch.any((input_integer < -128) | (input_integer > 127)):
                raise ValueError("signed activation is outside int8 range")
            input_zero_point = 128
            encoded_input = (input_integer + input_zero_point).to(torch.uint8)

        weight_integer = torch.round(quantized_weight).to(torch.int16)
        if torch.any((weight_integer < -128) | (weight_integer > 127)):
            raise ValueError("quantized weight is outside int8 range")

        integer_output = await self.integer_scheduler.forward_integer(
            encoded_input.detach().cpu().numpy(),
            weight_integer.to(torch.int8).detach().cpu().numpy(),
            input_zero_point=input_zero_point,
            stride=self.layer.stride,
            padding=self.layer.padding,
            dilation=self.layer.dilation,
            groups=self.layer.groups,
        )
        self.last_integer_output = integer_output.copy()

        output = torch.from_numpy(integer_output).to(
            device=input_tensor.device,
            dtype=input_tensor.dtype,
        )
        weight_scale = self.layer.qw.s.detach().abs().clamp(min=1e-12)
        if weight_scale.numel() == 1:
            weight_scale = weight_scale.expand(self.layer.out_channels)
        weight_scale = weight_scale.reshape(-1).to(
            device=input_tensor.device,
            dtype=input_tensor.dtype,
        )
        activation_scale = self.layer.qact.s.detach().abs().clamp(
            min=1e-12
        ).to(device=input_tensor.device, dtype=input_tensor.dtype)
        alpha = (activation_scale * weight_scale).view(1, -1, 1, 1)

        valid = torch.ones(
            (1, input_tensor.shape[1], input_tensor.shape[2], input_tensor.shape[3]),
            device=input_tensor.device,
            dtype=input_tensor.dtype,
        )
        weight_for_offset = weight_integer.to(
            device=input_tensor.device,
            dtype=input_tensor.dtype,
        )
        valid_weight_sum = F.conv2d(
            valid,
            weight_for_offset,
            stride=self.layer.stride,
            padding=self.layer.padding,
            dilation=self.layer.dilation,
            groups=self.layer.groups,
        )
        beta = self.layer.qact.beta.detach().to(
            device=input_tensor.device,
            dtype=input_tensor.dtype,
        )
        offset = valid_weight_sum * (
            beta * weight_scale
        ).view(1, -1, 1, 1)
        if self.layer.bias is not None:
            offset = offset + self.layer.bias.detach().to(
                device=input_tensor.device,
                dtype=input_tensor.dtype,
            ).view(1, -1, 1, 1)

        return output * alpha + offset
