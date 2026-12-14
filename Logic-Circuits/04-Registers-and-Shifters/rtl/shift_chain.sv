`timescale 1ns/1ns

module shifter_4bit (input clk, rst, shn, input [3:0] si, output logic [3:0] so);
    logic [3:0] stages [0:8];
    assign stages[0] = si;
    generate
        genvar i;
        for (i = 0; i < 8; i++) begin : gen_shift
            My_4bit_register reg_inst (
                .clk(clk),
                .rst(rst),
                .cen(shn),
                .d(stages[i]),
                .w(stages[i + 1])
            );
        end
    endgenerate

    assign so = stages[8];
endmodule
