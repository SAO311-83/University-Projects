// **************************************************************************************
// Filename: data_memory.sv
// Project: Processor Core
// Version: 1.0
// Date:
//
// Description:
//
// Dependencies:
//
// File content description:
// a simple data memory
//
// **************************************************************************************

module data_memory #(
    parameter ADDRESSWIDTH = 13
    //parameter cycle = 25 // ns
)
(
    input  logic        clk,
    input  logic        rst_n,

    // bus request
    input  logic        data_req_i,
    output logic        data_gnt_o,
	// core request
    input  logic [ADDRESSWIDTH-1:0] data_addr_i,

    // response to core
    output logic        data_rvalid_o,
    output logic [31:0] data_rdata_o,

	// write interface
	input  logic        data_we_i,
	input  logic [3:0]  data_be_i,
	input  logic [31:0] data_wdata_i
);

	logic [7:0] mem [0:(2**(ADDRESSWIDTH))-1];

	logic [ADDRESSWIDTH-1:0] adr_aligned;
    assign adr_aligned = {data_addr_i[ADDRESSWIDTH-1 : 2], 2'b0};

	always @(data_req_i or rst_n) begin
		data_gnt_o <= 1'b0;
		if (!rst_n) begin
			data_gnt_o <= 1'b0;
		end else begin
			data_gnt_o <= data_req_i;
		end
	end
	always @(posedge clk or negedge rst_n) begin
		if (!rst_n) begin
			data_rvalid_o <= 1'b0;
		end else begin
			if (data_req_i) begin
				data_rvalid_o <= 1'b1;
			end else begin
				data_rvalid_o <= 1'b0;
			end
		end
	end
	always @(posedge clk or negedge rst_n) begin
		if (!rst_n) begin
			data_rdata_o <= 32'h0;
		end else begin
			if (data_req_i && !data_we_i) begin
				data_rdata_o <= {mem[adr_aligned+3],mem[adr_aligned+2],mem[adr_aligned+1],mem[adr_aligned]};
			end
		end
	end
	always @(posedge clk) begin
		if (data_req_i && data_we_i) begin
			if (data_be_i[0]) mem[adr_aligned] 		<= data_wdata_i[7:0];
			if (data_be_i[1]) mem[adr_aligned+1]	<= data_wdata_i[15:8];
			if (data_be_i[2]) mem[adr_aligned+2]	<= data_wdata_i[23:16];
			if (data_be_i[3]) mem[adr_aligned+3]	<= data_wdata_i[31:24];
		end
	end

endmodule
