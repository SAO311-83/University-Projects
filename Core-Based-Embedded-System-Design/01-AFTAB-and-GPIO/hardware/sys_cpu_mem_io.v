`timescale 1ns/1ns

module topmodule_b #(
    parameter size = 32,
    parameter DATAWIDTH = 8,
    parameter ADDRESSWIDTH = 13,
    parameter FILE_NAME = "mem.hex"
)
(
    input wire clk,
    input wire rst,

    input wire [DATAWIDTH-1:0] port_in_0,
    input wire [DATAWIDTH-1:0] port_in_1,
    input wire [DATAWIDTH-1:0] port_in_2,
    input wire [DATAWIDTH-1:0] port_in_3,
    input wire [DATAWIDTH-1:0] port_in_4,
    input wire [DATAWIDTH-1:0] port_in_5,
    input wire [DATAWIDTH-1:0] port_in_6,
    input wire [DATAWIDTH-1:0] port_in_7,

    output wire [DATAWIDTH-1:0] port_out_0,
    output wire [DATAWIDTH-1:0] port_out_1,
    output wire [DATAWIDTH-1:0] port_out_2,
    output wire [DATAWIDTH-1:0] port_out_3
);

    wire Ready;
    wire [DATAWIDTH-1:0] memDataIn;
    wire [DATAWIDTH-1:0] memDataOut;
    wire memRead;
    wire memWrite;
    wire [size-1:0] memAddr;

    wire machineExternalInterrupt;
    wire machineTimerInterrupt;
    wire machineSoftwareInterrupt;
    wire userExternalInterrupt;
    wire userTimerInterrupt;
    wire userSoftwareInterrupt;
    wire [15:0] platformInterruptSignals;
    wire interruptProcessing;

    assign machineExternalInterrupt = 1'b0;
    assign machineTimerInterrupt    = 1'b0;
    assign machineSoftwareInterrupt = 1'b0;
    assign userExternalInterrupt    = 1'b0;
    assign userTimerInterrupt       = 1'b0;
    assign userSoftwareInterrupt    = 1'b0;
    assign platformInterruptSignals = 16'b0;

    wire mem_cs;
    wire gpio_cs;

    wire rd;
    wire wr;

    wire [ADDRESSWIDTH-1:0] mem_address;
    wire [3:0] gpio_address;

    wire [DATAWIDTH-1:0] mem_dataout;
    wire [DATAWIDTH-1:0] gpio_dataout;

    wire mem_ready;
    wire gpio_ready;

    assign rd = memRead;
    assign wr = memWrite;

    assign mem_cs  = (memAddr >= 32'h0000_0000) && (memAddr <= 32'h0000_1FFF);
    assign gpio_cs = memAddr[28];

    assign mem_address  = memAddr[ADDRESSWIDTH-1:0];
    assign gpio_address = memAddr[3:0];

    assign memDataIn = gpio_cs ? gpio_dataout :
                       mem_cs  ? mem_dataout  :
                       {DATAWIDTH{1'b0}};

    assign Ready = gpio_cs ? gpio_ready :
                      mem_cs  ? mem_ready  :
                       1'b0;


    aftab_core #(size) cpu (
        .clk(clk),
        .rst(rst),

        .memReady(Ready),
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
    ) memory (
        .clk(clk),
        .cs(mem_cs),
        .rd(rd),
        .wr(wr),
        .address(mem_address),
        .datain(memDataOut),
        .dataout(mem_dataout),
        .ready(mem_ready)
    );

    gpio #(
        .DATAWIDTH(DATAWIDTH)
    ) io (
        .clk(clk),
        .rst(rst),

        .cs(gpio_cs),
        .rd(rd),
        .wr(wr),
        .address(gpio_address),
        .datain(memDataOut),
        .dataout(gpio_dataout),
        .ready(gpio_ready),

        .port_in_0(port_in_0),
        .port_in_1(port_in_1),
        .port_in_2(port_in_2),
        .port_in_3(port_in_3),
        .port_in_4(port_in_4),
        .port_in_5(port_in_5),
        .port_in_6(port_in_6),
        .port_in_7(port_in_7),

        .port_out_0(port_out_0),
        .port_out_1(port_out_1),
        .port_out_2(port_out_2),
        .port_out_3(port_out_3)
    );

endmodule
