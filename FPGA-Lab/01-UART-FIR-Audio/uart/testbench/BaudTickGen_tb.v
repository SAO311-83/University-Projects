`timescale 1ns/1ps

module BaudTickGen_tb;
    reg clk;
    reg enable;
    wire tick;

    BaudTickGen #(
        .ClkFrequency(50000000),
        .Baud(115200),
        .Oversampling(1)
    ) dut (
        .clk(clk),
        .enable(enable),
        .tick(tick)
    );

    always #20 clk = ~clk;

    initial begin
        clk = 0;
        enable = 0;
        #2000;
        enable = 1;
        #1000000000;
        //enable = 0;
        #50000;
        $stop;
    end

    initial begin
        $monitor("time=%0t | enable=%b | tick=%b", $time, enable, tick);
    end
endmodule
