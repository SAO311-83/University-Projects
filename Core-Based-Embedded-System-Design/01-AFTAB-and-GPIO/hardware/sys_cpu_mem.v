`timescale 1ns/1ns

module topmodule_a #(
    parameter size = 32,
    parameter DATAWIDTH = 8,
    parameter ADDRESSWIDTH = 13,
	parameter FILE_NAME = "mem.hex"
    )
    (
    input wire clk,
    input wire rst
);

    wire memReady;
    wire [7:0] memDataIn;
    wire [7:0] memDataOut;
    wire memRead;
    wire memWrite;
    wire [size-1:0] memAddr;
    wire machineExternalInterrupt = 1'b0;
    wire machineTimerInterrupt = 1'b0;
    wire machineSoftwareInterrupt = 1'b0;
    wire userExternalInterrupt = 1'b0;
    wire userTimerInterrupt = 1'b0;
    wire userSoftwareInterrupt = 1'b0;
    wire [15:0] platformInterruptSignals = 16'b0;
    wire interruptProcessing;

    wire cs;
    wire rd;
    wire wr;
    wire [ADDRESSWIDTH-1:0] address;
    wire [DATAWIDTH-1:0] datain;
    wire [DATAWIDTH-1:0] dataout;
    wire ready;

    assign memDataIn = dataout;
    assign datain = memDataOut;
    assign memReady = ready;
    assign rd = memRead;
    assign wr = memWrite;
    assign address = memAddr[ADDRESSWIDTH-1:0];
    assign cs = (memAddr >= 32'h00000000 && memAddr <= 32'h00001FFF);

    aftab_core #(size) cpu (
    .clk(clk),
    .rst(rst),
    .memReady(memReady),
    .memDataIn(memDataIn),
    .memDataOut(memDataOut),
    .memRead(memRead),
    .memWrite(memWrite),
    .memAddr(memAddr),
    .machineExternalInterrupt(machineExternalInterrupt),
    .machineTimerInterrupt(machineTimerInterrupt),
    .machineSoftwareInterrupt(machineSoftwareInterrupt),
    .userExternalInterrupt(userExternalInterrupt),
    .userTimerInterrupt(userTimerInterrupt),
    .userSoftwareInterrupt(userSoftwareInterrupt),
    .platformInterruptSignals(platformInterruptSignals),
    .interruptProcessing(interruptProcessing)
);

general_memory #(
    DATAWIDTH,
    ADDRESSWIDTH,
	FILE_NAME
) memory
(
	.clk(clk),
	.cs(cs),
    .rd(rd),
    .wr(wr),
    .address(address),
    .datain(datain),
    .dataout(dataout),
    .ready(ready)
);
endmodule
