import cocotb
import numpy as np

from driver import AcceleratorDriver, start_clocks_and_reset
from scheduler import (
    Conv2dScheduler,
    LinearScheduler,
    QuantConv2dScheduler,
    QuantLinearScheduler,
)


async def check_mac_tile(driver):
    input_zero_point = 7
    input_tile = np.array([3, 7, 9, 15, 1], dtype=np.uint8)
    weight_tile = np.array(
        [
            [1, -2, 3, -4, 5],
            [-8, 7, -6, 5, -4],
            [12, 0, -3, 2, 1],
            [-1, -1, -1, -1, -1],
        ],
        dtype=np.int8,
    )
    bias = np.array([100, -200, 300, -400], dtype=np.int32)

    await driver.write_bias(bias)
    await driver.run_tile(input_tile, weight_tile, input_zero_point)
    actual = await driver.read_output(weight_tile.shape[0])

    centered = input_tile.astype(np.int32) - input_zero_point
    expected = bias + weight_tile.astype(np.int32) @ centered
    np.testing.assert_array_equal(actual, expected)


async def check_tiled_linear(driver):
    scheduler = LinearScheduler(driver)

    rng = np.random.default_rng(20260726)
    signed_input = rng.integers(
        -128, 128, size=(2, 37), dtype=np.int16
    ).astype(np.int8)
    encoded_input = (
        signed_input.astype(np.int16) + 128
    ).astype(np.uint8)
    quantized_weight = rng.integers(
        -128, 128, size=(35, 37), dtype=np.int16
    ).astype(np.int8)
    bias = rng.integers(-4096, 4096, size=35, dtype=np.int32)

    actual = await scheduler.forward_integer(
        encoded_input,
        quantized_weight,
        input_zero_point=128,
        accumulator_bias=bias,
    )

    expected = (
        signed_input.astype(np.int32)
        @ quantized_weight.astype(np.int32).T
        + bias
    )
    np.testing.assert_array_equal(actual, expected)


async def check_lsqplus_quant_linear(driver):
    import torch

    from lsqplus import QuantLinear

    torch.manual_seed(20260726)
    layer = QuantLinear(
        37,
        35,
        bias=True,
        a_bit=8,
        w_bit=8,
        all_positive=False,
        per_channel=True,
    )

    with torch.no_grad():
        layer.weight.normal_(mean=0.0, std=0.35)
        layer.bias.uniform_(-0.5, 0.5)
        layer.qact.s.fill_(0.125)
        layer.qact.beta.fill_(-0.3)
        layer.qact.init_state.fill_(1)
        layer.qw.s.copy_(torch.linspace(0.01, 0.05, layer.out_features))
        layer.qw.init_state.fill_(1)

    layer.eval()
    test_input = torch.randn(2, 37)
    with torch.no_grad():
        golden = layer(test_input)

    scheduler = QuantLinearScheduler(layer, driver)
    actual = await scheduler.forward(test_input)
    with torch.no_grad():
        quantized_input = torch.round(layer.qunatized_input(test_input)).to(
            torch.int32
        )
        quantized_weight = torch.round(layer.qunatized_weight()).to(torch.int32)
        integer_golden = (
            quantized_input @ quantized_weight.T
        ).cpu().numpy()
    np.testing.assert_array_equal(
        scheduler.last_integer_output,
        integer_golden,
    )
    torch.testing.assert_close(actual, golden, rtol=1e-5, atol=1e-5)


async def check_integer_grouped_conv2d(driver):
    scheduler = Conv2dScheduler(driver)
    rng = np.random.default_rng(20260727)

    signed_input = rng.integers(
        -16, 16, size=(1, 4, 5, 6), dtype=np.int16
    ).astype(np.int8)
    encoded_input = (
        signed_input.astype(np.int16) + 128
    ).astype(np.uint8)
    quantized_weight = rng.integers(
        -8, 8, size=(6, 2, 3, 2), dtype=np.int16
    ).astype(np.int8)

    actual = await scheduler.forward_integer(
        encoded_input,
        quantized_weight,
        input_zero_point=128,
        stride=(2, 1),
        padding=(1, 0),
        dilation=(1, 2),
        groups=2,
    )

    import torch
    import torch.nn.functional as F

    expected = F.conv2d(
        torch.from_numpy(signed_input.astype(np.float64)),
        torch.from_numpy(quantized_weight.astype(np.float64)),
        stride=(2, 1),
        padding=(1, 0),
        dilation=(1, 2),
        groups=2,
    ).round().to(torch.int32).numpy()
    np.testing.assert_array_equal(actual, expected)


async def check_lsqplus_quant_conv2d(driver):
    import torch

    from lsqplus import QuantConv2d

    torch.manual_seed(20260727)
    layer = QuantConv2d(
        4,
        6,
        kernel_size=(3, 2),
        stride=(2, 1),
        padding=(1, 0),
        dilation=(1, 2),
        groups=2,
        bias=True,
        a_bit=8,
        w_bit=8,
        all_positive=False,
        per_channel=True,
    )

    with torch.no_grad():
        layer.weight.normal_(mean=0.0, std=0.3)
        layer.bias.uniform_(-0.4, 0.4)
        layer.qact.s.fill_(0.125)
        layer.qact.beta.fill_(-0.25)
        layer.qact.init_state.fill_(1)
        layer.qw.s.copy_(torch.linspace(0.02, 0.07, layer.out_channels))
        layer.qw.init_state.fill_(1)

    layer.eval()
    test_input = torch.randn(1, 4, 5, 6)
    with torch.no_grad():
        golden = layer(test_input)

    scheduler = QuantConv2dScheduler(layer, driver)
    actual = await scheduler.forward(test_input)

    with torch.no_grad():
        quantized_input = torch.round(layer.qunatized_input(test_input)).to(
            torch.int32
        )
        quantized_weight = torch.round(layer.qunatized_weight()).to(torch.int32)
        integer_golden = torch.nn.functional.conv2d(
            quantized_input.to(torch.float64),
            quantized_weight.to(torch.float64),
            stride=layer.stride,
            padding=layer.padding,
            dilation=layer.dilation,
            groups=layer.groups,
        ).round().to(torch.int32).cpu().numpy()
    np.testing.assert_array_equal(
        scheduler.last_integer_output,
        integer_golden,
    )
    torch.testing.assert_close(actual, golden, rtol=1e-5, atol=1e-5)


@cocotb.test()
async def bit_parallel_driver_and_schedulers_match_golden_models(dut):
    await start_clocks_and_reset(dut)
    driver = AcceleratorDriver(dut)

    await check_mac_tile(driver)
    await check_tiled_linear(driver)
    await check_lsqplus_quant_linear(driver)
    await check_integer_grouped_conv2d(driver)
    await check_lsqplus_quant_conv2d(driver)
