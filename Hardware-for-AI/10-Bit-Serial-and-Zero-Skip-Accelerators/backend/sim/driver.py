import struct

import cocotb
import numpy as np
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer
from cocotbext.axi import AxiBus, AxiMaster


AXI_PERIOD_NS = 10
LOGIC_PERIOD_NS = 40
MAX_INPUT_SIZE = 32
MAX_PES = 32


class AcceleratorDriver:
    """Software view of the three AXI interfaces in cluster_wrapper."""

    def __init__(self, dut):
        self.dut = dut
        self.config = AxiMaster(
            AxiBus.from_prefix(dut, "s00_axi"),
            dut.s00_axi_aclk,
            dut.s00_axi_aresetn,
            reset_active_level=False,
        )
        self.input_weight = AxiMaster(
            AxiBus.from_prefix(dut, "s01_axi"),
            dut.s01_axi_aclk,
            dut.s01_axi_aresetn,
            reset_active_level=False,
        )
        self.result = AxiMaster(
            AxiBus.from_prefix(dut, "s02_axi"),
            dut.s02_axi_aclk,
            dut.s02_axi_aresetn,
            reset_active_level=False,
        )

    @staticmethod
    def _u32(value):
        return struct.pack("<I", value & 0xFFFFFFFF)

    async def write_bias(self, bias):
        bias = np.asarray(bias, dtype="<i4").reshape(-1)
        if not 1 <= bias.size <= MAX_PES:
            raise ValueError(f"bias length must be in [1, {MAX_PES}]")
        await self.result.write(0, bias.tobytes())

    async def run_tile(self, input_tile, weight_tile, input_zero_point=0):
        """Accumulate one [O0, I0] matrix-vector tile into the result RAM."""

        input_tile = np.asarray(input_tile, dtype=np.uint8).reshape(-1)
        weight_tile = np.asarray(weight_tile, dtype=np.int8)

        if weight_tile.ndim != 2:
            raise ValueError("weight_tile must have shape [output_count, input_count]")

        output_count, input_count = weight_tile.shape
        if input_tile.size != input_count:
            raise ValueError("input and weight tile input dimensions do not match")
        if not 1 <= input_count <= MAX_INPUT_SIZE:
            raise ValueError(f"input_count must be in [1, {MAX_INPUT_SIZE}]")
        if not 1 <= output_count <= MAX_PES:
            raise ValueError(f"output_count must be in [1, {MAX_PES}]")
        if not 0 <= int(input_zero_point) <= 255:
            raise ValueError("input_zero_point must fit in uint8")

        # Block 0 contains activations. Blocks 1..MAX_PES contain PE weights.
        await self.input_weight.write(0, input_tile.tobytes())
        for pe, row in enumerate(weight_tile):
            await self.input_weight.write(
                (pe + 1) * MAX_INPUT_SIZE,
                np.ascontiguousarray(row, dtype=np.int8).tobytes(),
            )

        # Byte layout:
        #   0: start, 1: input zero point, 2..3: input_count - 1
        #   4..5: output_count - 1, 6: done
        await self.config.write(4, self._u32(output_count - 1))
        control = (
            1
            | (int(input_zero_point) << 8)
            | ((input_count - 1) << 16)
        )
        await self.config.write(0, self._u32(control))

        for _ in range(1000):
            response = await self.config.read(4, 4)
            status = int.from_bytes(response.data, byteorder="little", signed=False)
            if status & (1 << 16):
                break
            await Timer(LOGIC_PERIOD_NS, units="ns")
        else:
            raise TimeoutError("accelerator did not assert done")

        await self.config.write(0, self._u32(0))
        for _ in range(100):
            response = await self.config.read(4, 4)
            status = int.from_bytes(response.data, byteorder="little", signed=False)
            if not status & (1 << 16):
                break
            await Timer(LOGIC_PERIOD_NS, units="ns")
        else:
            raise TimeoutError("accelerator did not clear done")

    async def read_output(self, output_count):
        if not 1 <= output_count <= MAX_PES:
            raise ValueError(f"output_count must be in [1, {MAX_PES}]")
        response = await self.result.read(0, output_count * 4)
        return np.frombuffer(response.data, dtype="<i4").copy()


async def start_clocks_and_reset(dut):
    for signal in (dut.s00_axi_aclk, dut.s01_axi_aclk, dut.s02_axi_aclk):
        cocotb.start_soon(Clock(signal, AXI_PERIOD_NS, units="ns").start())
    cocotb.start_soon(Clock(dut.logic_clk, LOGIC_PERIOD_NS, units="ns").start())

    dut.s00_axi_aresetn.value = 0
    dut.s01_axi_aresetn.value = 0
    dut.s02_axi_aresetn.value = 0
    dut.logic_rstn.value = 0
    await Timer(10 * LOGIC_PERIOD_NS, units="ns")

    await RisingEdge(dut.s00_axi_aclk)
    dut.s00_axi_aresetn.value = 1
    dut.s01_axi_aresetn.value = 1
    dut.s02_axi_aresetn.value = 1
    dut.logic_rstn.value = 1
    await Timer(5 * LOGIC_PERIOD_NS, units="ns")
