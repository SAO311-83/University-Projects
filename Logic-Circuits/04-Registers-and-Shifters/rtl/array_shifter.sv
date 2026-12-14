`timescale 1ns/1ns

module shifter_2d(input clk, shn, input [3:0] si, output logic [3:0] so [0:8]);
    always@(posedge clk) begin
        if (shn) begin
        so[0] = si;
            for (int i = 0; i < 8; i++) begin
                so[i + 1] = so[i];
            end
     end
    end
endmodule
