`timescale 1ns/1ns

module topmodule_error_tb;

    parameter size = 32;
    parameter DATAWIDTH = 8;
    parameter ADDRESSWIDTH = 13;
    parameter FILE_NAME = "partB_bonus.hex";

    parameter CLK_PERIOD = 10;
    parameter RESET_TIME = 50;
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

        port_in_0 = 8'd0;
        port_in_1 = 8'd0;
        port_in_2 = 8'd0;
        port_in_3 = 8'd0;
        port_in_4 = 8'd0;
        port_in_5 = 8'd0;
        port_in_6 = 8'd0;
        port_in_7 = 8'd0;

        cycle_count = 0;

        #(RESET_TIME);
        rst = 1'b0;

        $display("========================================");
        $display(" GPIO ERROR BIT TEST STARTED ");
        $display(" C++ program:");
        $display(" CONTROL_REGISTER = 0x02");
        $display(" INPUT_PORT0      = 5");
        $display("----------------------------------------");
        $display(" Expected:");
        $display(" CPU writes to GPIO input port address 0x10000008");
        $display(" GPIO status error bit sts[5] becomes 1");
        $display("========================================");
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

        while (uut.io.sts[5] != 1'b1 && cycle_count < MAX_CYCLES) begin
            @(posedge clk);
        end

        $display("========================================");
        $display(" GPIO ERROR BIT TEST FINISHED ");
        $display(" Cycle count      = %0d", cycle_count);
        $display(" Time             = %0d ns", cycle_count * CLK_PERIOD);
        $display("----------------------------------------");
        $display(" GPIO CTL         = 0x%02h", uut.io.ctl);
        $display(" GPIO STS         = 0x%02h", uut.io.sts);
        $display(" ERROR bit[5]     = %0b", uut.io.sts[5]);
        $display("----------------------------------------");
        $display(" port_out_0       = 0x%02h", port_out_0);
        $display(" port_out_1       = 0x%02h", port_out_1);
        $display(" port_out_2       = 0x%02h", port_out_2);
        $display(" port_out_3       = 0x%02h", port_out_3);

        if (uut.io.sts[5] == 1'b1) begin
            $display(" TEST PASSED: error bit is set ");
        end else begin
            $display(" TEST FAILED: error bit is not set ");
        end

        $display("========================================");

        #100;
        $stop;
    end

endmodule
