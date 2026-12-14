// **************************************************************************************
// Filename: buffer_2port.sv
// Project: Processor Core
// Version: 1.0
// Date:
//
// Description:
//
// Dependencies:
//
// File content description:
// a simple dual port memory
//
// **************************************************************************************

module buffer_2port #(
    parameter ADDRESSWIDTH = 12
)
(
    input  logic        clk,
    input  logic        rst,
	input  logic        cs,

	input  logic        rd_i,
	input  logic [ADDRESSWIDTH-1:0] rd_address_i,
	output logic [31:0] 			rd_data_o,

	input  logic        wr_i,
    input  logic [ADDRESSWIDTH-1:0] wr_address_i,
	input  logic [31:0] 			wr_data_i
);

	logic [31:0] mem [0:(2**(ADDRESSWIDTH))-1];	// 32-bit Memory with 2^ADDRESSWIDTH elements

	// read port
	always @(posedge clk or negedge rst) begin
		if (rst) begin
			rd_data_o <= 32'h0;
		end else begin
			if (rd_i && cs) begin
				rd_data_o <= mem[rd_address_i];
			end else
				rd_data_o <= 32'b0;
		end
	end

	// write port
	always @(posedge clk or negedge rst) begin
		if (wr_i && cs) begin
			 mem[wr_address_i] <= wr_data_i;
		end
	end

endmodule
