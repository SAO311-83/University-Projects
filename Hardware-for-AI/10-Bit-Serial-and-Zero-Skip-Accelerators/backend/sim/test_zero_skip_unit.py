import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer


def signed_value(signal):
    return signal.value.signed_integer


async def load_and_multiply(dut, input_value, weight):
    dut.consume.value = 0
    dut.input_value.value = input_value
    dut.weight.value = weight
    dut.load.value = 1
    await RisingEdge(dut.clk)
    await Timer(1, units="ps")
    dut.load.value = 0

    positions = []
    while int(dut.valid.value):
        positions.append(int(dut.shift_amount.value))
        dut.consume.value = 1
        await RisingEdge(dut.clk)
        await Timer(1, units="ps")

    dut.consume.value = 0
    return positions


@cocotb.test()
async def zero_skip_cycles_equal_input_popcount(dut):
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    dut.rstn.value = 0
    dut.clear.value = 0
    dut.load.value = 0
    dut.consume.value = 0
    dut.input_value.value = 0
    dut.weight.value = 0
    dut.bias.value = 0
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    await Timer(1, units="ps")
    dut.rstn.value = 1

    bias = 211
    dut.bias.value = bias
    dut.clear.value = 1
    await RisingEdge(dut.clk)
    await Timer(1, units="ps")
    dut.clear.value = 0

    vectors = [
        (0, -128),
        (1, 127),
        (2, -73),
        (0b01010101, 19),
        (-1, -11),
        (-128, 31),
        (-42, -37),
    ]
    expected = bias
    for input_value, weight in vectors:
        positions = await load_and_multiply(dut, input_value, weight)
        unsigned_input = input_value & 0xFF
        expected_positions = [
            bit for bit in range(8) if unsigned_input & (1 << bit)
        ]
        assert positions == expected_positions
        assert len(positions) == unsigned_input.bit_count()

        expected += input_value * weight
        assert signed_value(dut.accumulator) == expected
