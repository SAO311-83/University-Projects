import json
import math
import os
from pathlib import Path

import cocotb
import numpy as np
from cocotb.utils import get_sim_time

from driver import AcceleratorDriver, LOGIC_PERIOD_NS, start_clocks_and_reset
from scheduler import LinearScheduler


VARIANT_NAMES = {
    0: "bit_parallel_4pe",
    1: "bit_serial_32pe",
    2: "zero_skip_32pe",
}


@cocotb.test()
async def compare_same_linear_layer_with_eight_times_more_serial_pes(dut):
    await start_clocks_and_reset(dut)
    driver = AcceleratorDriver(dut)

    variant = int(os.environ.get("CORE_VARIANT", "0"))
    if variant not in VARIANT_NAMES:
        raise ValueError(f"unsupported CORE_VARIANT={variant}")

    # The serial designs use 32 PEs; the bit-parallel baseline is scheduled
    # onto four PEs so the comparison has the requested 8x PE ratio.
    scheduler_pes = 4 if variant == 0 else 32
    scheduler = LinearScheduler(driver, max_pes=scheduler_pes)

    signed_input = np.array(
        [0, 1, 2, 4, 8, 16, 32, 64, 3, 5, 9, 17, 33, 65, 0, 0, 7],
        dtype=np.int8,
    ).reshape(1, -1)
    encoded_input = (
        signed_input.astype(np.int16) + 128
    ).astype(np.uint8)
    rng = np.random.default_rng(20260728)
    weights = rng.integers(
        -32, 32, size=(32, signed_input.shape[1]), dtype=np.int16
    ).astype(np.int8)
    bias = rng.integers(-512, 512, size=32, dtype=np.int32)

    start_ns = float(get_sim_time(units="ns"))
    actual = await scheduler.forward_integer(
        encoded_input,
        weights,
        input_zero_point=128,
        accumulator_bias=bias,
    )
    end_ns = float(get_sim_time(units="ns"))

    expected = (
        signed_input.astype(np.int32) @ weights.astype(np.int32).T + bias
    )
    np.testing.assert_array_equal(actual, expected)

    duration_ns = end_ns - start_ns
    result = {
        "variant": VARIANT_NAMES[variant],
        "configured_pes": scheduler_pes,
        "input_features": int(signed_input.shape[1]),
        "output_features": int(weights.shape[0]),
        "logic_period_ns": LOGIC_PERIOD_NS,
        "end_to_end_ns": duration_ns,
        "end_to_end_logic_cycles": math.ceil(duration_ns / LOGIC_PERIOD_NS),
        "compute_cycles_without_overhead": (
            signed_input.shape[1] * 8
            if variant == 1
            else sum((int(value) & 0xFF).bit_count() for value in signed_input[0])
            if variant == 2
            else signed_input.shape[1] * math.ceil(weights.shape[0] / scheduler_pes)
        ),
        "activation_popcount": sum(
            (int(value) & 0xFF).bit_count() for value in signed_input[0]
        ),
    }

    output_directory = Path("benchmark_results")
    output_directory.mkdir(exist_ok=True)
    output_path = output_directory / f"{VARIANT_NAMES[variant]}.json"
    output_path.write_text(json.dumps(result, indent=2) + "\n")
    dut._log.warning("benchmark %s", result)
