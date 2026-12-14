`timescale 1ns/1ns

module topmodule_matrix_fixed_tb;

    parameter size = 32;
    parameter DATAWIDTH = 8;
    parameter ADDRESSWIDTH = 13;
    parameter FILE_NAME = "partC.hex";

    parameter CLK_PERIOD = 10;
    parameter RESET_TIME = 50;
    parameter INPUT_APPLY_DELAY = 1000;
    parameter MAX_CYCLES = 200000;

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

    reg [DATAWIDTH-1:0] exp_c0;
    reg [DATAWIDTH-1:0] exp_c1;
    reg [DATAWIDTH-1:0] exp_c2;
    reg [DATAWIDTH-1:0] exp_c3;

    integer cycle_count;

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
        cycle_count = 0;

        port_in_0 = 8'd0;
        port_in_1 = 8'd0;
        port_in_2 = 8'd0;
        port_in_3 = 8'd0;
        port_in_4 = 8'd0;
        port_in_5 = 8'd0;
        port_in_6 = 8'd0;
        port_in_7 = 8'd0;

        exp_c0 = 8'd19;
        exp_c1 = 8'd22;
        exp_c2 = 8'd43;
        exp_c3 = 8'd50;

        #(RESET_TIME);
        rst = 1'b0;

        #(INPUT_APPLY_DELAY);

        $display("========================================");
        $display("PART C FIXED MATRIX TEST STARTED");
        $display("A = [1 2; 3 4]");
        $display("B = [5 6; 7 8]");
        $display("Expected C = [19 22; 43 50]");
        $display("========================================");

        port_in_0 = 8'd1;   // a0
        port_in_1 = 8'd2;   // a1
        port_in_2 = 8'd3;   // a2
        port_in_3 = 8'd4;   // a3

        port_in_4 = 8'd5;   // b0
        port_in_5 = 8'd6;   // b1
        port_in_6 = 8'd7;   // b2
        port_in_7 = 8'd8;   // b3
    end

    always @(posedge clk) begin
        if (rst)
            cycle_count <= 0;
        else
            cycle_count <= cycle_count + 1;
    end

    always @(posedge clk) begin
        if (!rst && uut.memWrite) begin
            $display("WRITE: cycle=%0d addr=0x%08h data=0x%02h gpio_cs=%b",
                     cycle_count,
                     uut.memAddr,
                     uut.memDataOut,
                     uut.gpio_cs);
        end
    end

    initial begin
        wait (!rst);

        while ((port_out_0 != exp_c0 ||
                port_out_1 != exp_c1 ||
                port_out_2 != exp_c2 ||
                port_out_3 != exp_c3) &&
                cycle_count < MAX_CYCLES) begin
            @(posedge clk);
        end

        $display("========================================");
        $display("PART C FIXED MATRIX TEST FINISHED");
        $display("Cycle count      = %0d", cycle_count);
        $display("Execution time   = %0d ns", cycle_count * CLK_PERIOD);
        $display("Execution time   = %0d us", (cycle_count * CLK_PERIOD) / 1000);
        $display("----------------------------------------");
        $display("Output C0 = %0d, expected = %0d", port_out_0, exp_c0);
        $display("Output C1 = %0d, expected = %0d", port_out_1, exp_c1);
        $display("Output C2 = %0d, expected = %0d", port_out_2, exp_c2);
        $display("Output C3 = %0d, expected = %0d", port_out_3, exp_c3);
        $display("----------------------------------------");
        $display("GPIO CTL  = 0x%02h", uut.io.ctl);
        $display("GPIO STS  = 0x%02h", uut.io.sts);

        if (port_out_0 == exp_c0 &&
            port_out_1 == exp_c1 &&
            port_out_2 == exp_c2 &&
            port_out_3 == exp_c3) begin
            $display("TEST PASSED");
        end else begin
            $display("TEST FAILED");
        end

        $display("========================================");

        #100;
        $stop;
    end

endmodule
