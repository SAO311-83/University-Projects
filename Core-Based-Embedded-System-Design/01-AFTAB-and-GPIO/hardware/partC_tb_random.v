`timescale 1ns/1ns

module topmodule_matrix_random_tb;

    parameter size = 32;
    parameter DATAWIDTH = 8;
    parameter ADDRESSWIDTH = 13;
    parameter FILE_NAME = "partC.hex";

    parameter TEST_COUNT = 5;
    parameter INPUT_PERIOD_NS = 100000;   // 100 us
    parameter CLOCK_PERIOD_NS = 10;
    parameter RESET_TIME_NS = 50;
    parameter INIT_WAIT_NS = 1000;
    parameter MAX_WAIT_CYCLES = 10000;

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

    integer i;
    integer pass_count;
    integer fail_count;

    reg [7:0] a0;
    reg [7:0] a1;
    reg [7:0] a2;
    reg [7:0] a3;

    reg [7:0] b0;
    reg [7:0] b1;
    reg [7:0] b2;
    reg [7:0] b3;

    reg [7:0] exp_c0;
    reg [7:0] exp_c1;
    reg [7:0] exp_c2;
    reg [7:0] exp_c3;

    integer cycles_to_result;
    integer max_cycles_to_result;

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

    always #(CLOCK_PERIOD_NS / 2) clk = ~clk;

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

        pass_count = 0;
        fail_count = 0;
        max_cycles_to_result = 0;

        #(RESET_TIME_NS);
        rst = 1'b0;

        #(INIT_WAIT_NS);

        $display("========================================");
        $display("PART C-2 RANDOM MATRIX TEST STARTED");
        $display("New input matrices every 100 us");
        $display("Random unsigned inputs between 0 and 10");
        $display("========================================");

        for (i = 0; i < TEST_COUNT; i = i + 1) begin

            a0 = ($random & 32'h7fffffff) % 11;
            a1 = ($random & 32'h7fffffff) % 11;
            a2 = ($random & 32'h7fffffff) % 11;
            a3 = ($random & 32'h7fffffff) % 11;

            b0 = ($random & 32'h7fffffff) % 11;
            b1 = ($random & 32'h7fffffff) % 11;
            b2 = ($random & 32'h7fffffff) % 11;
            b3 = ($random & 32'h7fffffff) % 11;

            exp_c0 = a0 * b0 + a1 * b2;
            exp_c1 = a0 * b1 + a1 * b3;
            exp_c2 = a2 * b0 + a3 * b2;
            exp_c3 = a2 * b1 + a3 * b3;

            port_in_0 = 8'd0;
            port_in_1 = 8'd0;
            port_in_2 = 8'd0;
            port_in_3 = 8'd0;
            port_in_4 = 8'd0;
            port_in_5 = 8'd0;
            port_in_6 = 8'd0;
            port_in_7 = 8'd0;

            #20;

            port_in_0 = a0;
            port_in_1 = a1;
            port_in_2 = a2;
            port_in_3 = a3;

            port_in_4 = b0;
            port_in_5 = b1;
            port_in_6 = b2;
            port_in_7 = b3;

            $display("----------------------------------------");
            $display("TEST %0d", i);
            $display("A = [%0d %0d; %0d %0d]", a0, a1, a2, a3);
            $display("B = [%0d %0d; %0d %0d]", b0, b1, b2, b3);
            $display("Expected C = [%0d %0d; %0d %0d]",
                     exp_c0, exp_c1, exp_c2, exp_c3);

            cycles_to_result = 0;

            while ((port_out_0 != exp_c0 ||
                    port_out_1 != exp_c1 ||
                    port_out_2 != exp_c2 ||
                    port_out_3 != exp_c3) &&
                    cycles_to_result < MAX_WAIT_CYCLES) begin
                @(posedge clk);
                cycles_to_result = cycles_to_result + 1;
            end

            if (cycles_to_result > max_cycles_to_result)
                max_cycles_to_result = cycles_to_result;

            $display("Output C = [%0d %0d; %0d %0d]",
                     port_out_0, port_out_1, port_out_2, port_out_3);
            $display("Cycles to result = %0d", cycles_to_result);
            $display("Time to result   = %0d ns", cycles_to_result * CLOCK_PERIOD_NS);

            if (port_out_0 == exp_c0 &&
                port_out_1 == exp_c1 &&
                port_out_2 == exp_c2 &&
                port_out_3 == exp_c3) begin
                $display("TEST %0d PASSED", i);
                pass_count = pass_count + 1;
            end else begin
                $display("TEST %0d FAILED", i);
                fail_count = fail_count + 1;
            end

            #(INPUT_PERIOD_NS);
        end

        $display("========================================");
        $display("PART C-2 RANDOM MATRIX TEST FINISHED");
        $display("Total tests = %0d", TEST_COUNT);
        $display("Passed      = %0d", pass_count);
        $display("Failed      = %0d", fail_count);
        $display("Max cycles to result = %0d", max_cycles_to_result);
        $display("Max execution time   = %0d ns", max_cycles_to_result * CLOCK_PERIOD_NS);
        $display("Max execution time   = %0d us", (max_cycles_to_result * CLOCK_PERIOD_NS) / 1000);

        if ((max_cycles_to_result * CLOCK_PERIOD_NS) < INPUT_PERIOD_NS) begin
            $display("REAL-TIME CHECK PASSED");
            $display("The system finishes before the next 100 us input arrives.");
        end else begin
            $display("REAL-TIME CHECK FAILED");
            $display("The system does not finish before the next 100 us input arrives.");
        end

        if (fail_count == 0)
            $display("ALL RANDOM TESTS PASSED");
        else
            $display("SOME RANDOM TESTS FAILED");

        $display("GPIO CTL = 0x%02h", uut.io.ctl);
        $display("GPIO STS = 0x%02h", uut.io.sts);
        $display("========================================");

        #100;
        $stop;
    end

endmodule
