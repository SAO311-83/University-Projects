// **************************************************************************************
// Filename: counter.sv
// Project:
// Version: 1.0
// Date:
//
// Description:
//
// Dependencies:
//
// File content description: a simple counter
//
//
// **************************************************************************************

module counter #(
    parameter WIDTH = 10
)
(
	input  logic clk,
	input  logic rst,
	input  logic en,
	input  logic clr,
	output logic [WIDTH-1:0] cnt_o
);

	always @(posedge clk, rst) begin
		if (rst == 1'b1)
			cnt_o <= {WIDTH{1'b0}};
		else if (clr == 1'b1)
			cnt_o <= {WIDTH{1'b0}};
		else if (en == 1'b1)
			cnt_o <= cnt_o + 1;
	end

endmodule
