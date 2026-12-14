`timescale 1ns/1ns

module tb_topmodule_a;

    parameter CLK_PERIOD_NS = 10;
    parameter RESET_TIME_NS = 50;
    parameter SIM_TIMEOUT_NS = 200000;

    parameter RESULT_ADDR = 32'h00001100;

    parameter size = 32;
    parameter DATAWIDTH = 8;
    parameter ADDRESSWIDTH = 13;
    parameter FILE_NAME = "partA.hex";

    reg clk;
    reg rst;

    integer cycle_count;


    topmodule_a #(
        .size(size),
        .DATAWIDTH(DATAWIDTH),
        .ADDRESSWIDTH(ADDRESSWIDTH),
        .FILE_NAME(FILE_NAME)
    ) dut (
        .clk(clk),
        .rst(rst)
    );


    initial begin
        clk = 1'b0;
    end

    always #(CLK_PERIOD_NS / 2) clk = ~clk;

    initial begin
        rst = 1'b1;
        #(RESET_TIME_NS);
        rst = 1'b0;
    end


    initial begin
        $display("========================================");
        $display(" Part A Simulation Started ");
        $display(" Clock Period  = %0d ns", CLK_PERIOD_NS);
        $display(" Reset Time    = %0d ns", RESET_TIME_NS);
        $display(" Timeout       = %0d ns", SIM_TIMEOUT_NS);
        $display(" Result Addr   = 0x%08h", RESULT_ADDR);
        $display("========================================");

        #(SIM_TIMEOUT_NS);

        $display("========================================");
        $display(" Simulation Timeout ");
        $display(" No write detected to result address ");
        $display(" Cycle Count = %0d", cycle_count);
        $display("========================================");

        $stop;
    end

    initial begin
        cycle_count = 0;
    end

    always @(posedge clk) begin
        if (rst)
            cycle_count <= 0;
        else
            cycle_count <= cycle_count + 1;
    end

    always @(posedge clk) begin
        if (!rst && dut.memWrite && dut.memAddr == RESULT_ADDR) begin
            $display("========================================");
            $display(" Final Write Detected ");
            $display(" Address          = 0x%08h", dut.memAddr);
            $display(" Data on Bus      = 0x%02h", dut.memDataOut);
            $display(" Execution Cycles = %0d", cycle_count);
            $display(" Execution Time   = %0d ns", cycle_count * CLK_PERIOD_NS);
            $display("========================================");

            $stop;
        end
    end

endmodule
