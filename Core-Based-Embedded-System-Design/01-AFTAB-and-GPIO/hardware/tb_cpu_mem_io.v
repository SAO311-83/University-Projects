`timescale 1ns/1ns

module topmodule_tb;

    parameter size = 32;
    parameter DATAWIDTH = 8;
    parameter ADDRESSWIDTH = 13;
    parameter FILE_NAME = "partB.hex";

    parameter CLK_PERIOD = 10;
    parameter INPUT_DELAY = 1000;
    parameter MAX_CYCLES = 200000;

    parameter INPUT_N = 8'd15;
    parameter EXPECTED_RESULT = 32'h77775800;

    reg clk;
    reg rst;

    reg [DATAWIDTH-1:0] port_in_0;
    reg [DATAWIDTH-1:0] port_in_1;
    reg [DATAWIDTH-1:0] port_in_2;
    reg [DATAWIDTH-1:0] port_in_3;
    reg [DATAWIDTH-1:0] port_in_4;
    reg [DATAWIDTH-1:0] port_in_5;
    reg [DATAWIDTH-1:0] port_in_6;
    reg [DATAWIDTH-1:0] port_in_7;

    wire [DATAWIDTH-1:0] port_out_0;
    wire [DATAWIDTH-1:0] port_out_1;
    wire [DATAWIDTH-1:0] port_out_2;
    wire [DATAWIDTH-1:0] port_out_3;

    reg [31:0] result;

    topmodule_b #(
        .size(size),
        .DATAWIDTH(DATAWIDTH),
        .ADDRESSWIDTH(ADDRESSWIDTH),
        .FILE_NAME(FILE_NAME)
    ) uut (
        .clk(clk),
        .rst(rst),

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

    always #(CLK_PERIOD / 2) clk = ~clk;

    initial begin
        clk = 1'b0;
        rst = 1'b1;

        port_in_0 = 8'd0;
        port_in_1 = 8'd0;
        port_in_2 = 8'd0;
        port_in_3 = 8'd0;
        port_in_4 = 8'd0;
        port_in_5 = 8'd0;
        port_in_6 = 8'd0;
        port_in_7 = 8'd0;

        #50;
        rst = 1'b0;


        #(INPUT_DELAY);
        port_in_0 = INPUT_N;

        wait_for_result;

        result = {
            port_out_3,
            port_out_2,
            port_out_1,
            port_out_0
        };

        $display("========================================");
        $display("GPIO factorial test finished");
        $display("Input n            = %0d", port_in_0);
        $display("Output HEX         = 0x%08h", result);
        $display("Output DEC         = %0d", result);
        $display("Expected 15! full  = 1307674368000");
        $display("Expected 32-bit    = 0x%08h", EXPECTED_RESULT);
        $display("Expected DEC       = %0d", EXPECTED_RESULT);

        if (result == EXPECTED_RESULT) begin
            $display("TEST PASSED");
        end else begin
            $display("TEST FAILED");
        end

        $display("port_out_0 = 0x%02h", port_out_0);
        $display("port_out_1 = 0x%02h", port_out_1);
        $display("port_out_2 = 0x%02h", port_out_2);
        $display("port_out_3 = 0x%02h", port_out_3);

        $display("GPIO CTL   = 0x%02h", uut.io.ctl);
        $display("GPIO STS   = 0x%02h", uut.io.sts);
        $display("========================================");

        #100;
        $stop;
    end

    task wait_for_result;
        integer cycle_count;
        begin
            cycle_count = 0;

            while ({
                port_out_3,
                port_out_2,
                port_out_1,
                port_out_0
            } != EXPECTED_RESULT && cycle_count < MAX_CYCLES) begin
                @(posedge clk);
                cycle_count = cycle_count + 1;
            end

            $display("Cycle count after applying input = %0d", cycle_count);
            $display("Execution time after input = %0d ns", cycle_count * CLK_PERIOD);
        end
    endtask

endmodule
