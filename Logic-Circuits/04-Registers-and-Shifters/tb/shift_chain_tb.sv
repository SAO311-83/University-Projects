`timescale 1ns/1ns

module tb_shifter_4bit;
    logic clk = 1'b0;
    logic rst = 0;
    logic shn = 1;
    logic [3:0] si = 4'b1;
    wire [3:0] so;

    shifter_4bit test (
        .clk(clk),
        .rst(rst),
        .shn(shn),
        .si(si),
        .so(so)
    );
        always #5 clk = ~clk;
    initial begin
    clk = 0;
        rst = 0;
        shn = 1;
        si = 4'b0010;
    repeat(10)#7 si = $random;
    #5 shn = 0;
    repeat(3)#10 si = $random;
    #5 shn = 1;
    repeat(5)#7 si = $random;
    #10 si = 4'd1;
    #10 rst = 1;
    #10 rst = 0;
    #10 $stop;
    end
endmodule
