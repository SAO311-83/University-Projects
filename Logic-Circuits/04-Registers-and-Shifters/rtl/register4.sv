`timescale 1ns/1ns

module My_4bit_register(input clk, rst, cen, input [3:0] d, output logic [3:0] w);
    always @(posedge clk, posedge rst) begin
        if (rst)
            w <= 4'b0000;
        else if (cen)
            w <= d;
    end
endmodule
