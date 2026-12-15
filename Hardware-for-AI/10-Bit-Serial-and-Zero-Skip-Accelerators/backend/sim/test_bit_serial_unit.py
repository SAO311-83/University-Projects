import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer


def signed_value(signal):
    return signal.value.signed_integer


async def load_and_multiply(dut, input_value, weight):
    dut.step.value = 0
    dut.input_value.value = input_value
    dut.weight.value = weight
    dut.load.value = 1
    await RisingEdge(dut.clk)
    await Timer(1, units="ps")
    dut.load.value = 0
    dut.step.value = 1

    observed_bits = []
    for expected_shift in range(8):
        await Timer(1, units="ps")
        assert int(dut.shift_amount.value) == expected_shift
        serial_bit = int(dut.serial_bit.value)
        sign_bit = int(dut.sign_bit.value)
        await RisingEdge(dut.clk)
        await Timer(1, units="ps")
        observed_bits.append(
            (
                expected_shift,
                serial_bit,
                sign_bit,
                signed_value(dut.accumulator),
            )
        )

    dut.step.value = 0
    return observed_bits


@cocotb.test()
async def signed_bit_serial_pe_matches_parallel_products(dut):
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    dut.rstn.value = 0
    dut.clear.value = 0
    dut.load.value = 0
    dut.step.value = 0
    dut.input_value.value = 0
    dut.weight.value = 0
    dut.bias.value = 0
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    await Timer(1, units="ps")
    dut.rstn.value = 1

    bias = -317
    dut.bias.value = bias
    dut.clear.value = 1
    await RisingEdge(dut.clk)
    await Timer(1, units="ps")
    dut.clear.value = 0
    vectors = [
        (0, -128),
        (1, 127),
        (-1, 73),
        (127, -128),
        (-128, -127),
        (37, -19),
        (-42, 31),
    ]
    expected = bias
    for input_value, weight in vectors:
        trace = await load_and_multiply(dut, input_value, weight)
        expected += input_value * weight
        assert signed_value(dut.accumulator) == expected

        # Eight cycles are always consumed, including cycles for zero bits.
        assert [shift for shift, _, _, _ in trace] == list(range(8))
        assert trace[-1][2] == 1
