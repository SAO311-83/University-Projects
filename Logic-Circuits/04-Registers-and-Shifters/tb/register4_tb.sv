`timescale 1ns/1ns

module My_4bit_register_TB;
    logic clk = 1'b0;
    logic rst = 0;
    logic cen = 0;
    logic [3:0] d = 3'b0;
    wire [3:0] w;

    My_4bit_register uut(.clk(clk), .rst(rst), .cen(cen), .d(d), .w(w));
        always #5 clk <= ~clk;

        initial begin
        #10 d <= 4'd1; rst = 0; cen = 0;
        #10 d <= 4'd2; rst = 0; cen = 1;
        #10 d <= 4'd3; rst = 1;
        #10 d <= 4'd4; rst = 0; cen = 1;
        #12 d <= 4'd5;
        #12 d <= 4'd6; rst = 1; cen = 0;
        #16 d <= 4'd7;
        #12 d <= 4'd8; cen= 1;
        #18;
    $stop;
    end
endmodule
