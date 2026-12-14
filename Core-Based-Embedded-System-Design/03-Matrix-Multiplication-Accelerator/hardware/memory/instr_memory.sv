// **************************************************************************************
// Filename: instr_memory.sv
// Project: Processor Core
// Version: 1.0
// Date:
//
// Description:
//
// Dependencies:
//
// File content description:
// a simple instrruction memory
//
// **************************************************************************************

module instr_memory #(
    parameter ADDRESSWIDTH = 13,
	parameter FILE_NAME = "mem.hex"
    //parameter cycle = 25 // ns
)
(
    input  logic        clk,
    input  logic        rst_n,

    // bus request
    input  logic        instr_req_i,
    output logic        instr_gnt_o,
	// core request
    input  logic [ADDRESSWIDTH-1:0] instr_addr_i,

    // response to core
    output logic        instr_rvalid_o,
    output logic [31:0] instr_rdata_o
);

	logic [7:0] mem [0:(2**(ADDRESSWIDTH))-1];

	logic [ADDRESSWIDTH-1:0] adr_aligned;
    assign adr_aligned = {instr_addr_i[ADDRESSWIDTH-1 : 2], 2'b0};

	always @(rst_n or instr_req_i) begin
		instr_gnt_o <= 1'b0;
		if (!rst_n) begin
			instr_gnt_o <= 1'b0;
		end else begin
			instr_gnt_o <= instr_req_i;
		end
	end
	always @(posedge clk or negedge rst_n) begin
		if (!rst_n) begin
			instr_rvalid_o <= 1'b0;
		end else begin
			instr_rvalid_o <= instr_req_i;
		end
	end
	always @(posedge clk or negedge rst_n) begin
		if (!rst_n) begin
			instr_rdata_o <= 32'h00000000;  // NOP: ADDI x0, x0, 0
		end else begin
			if (instr_req_i) begin
				instr_rdata_o <= {mem[adr_aligned+3], mem[adr_aligned+2], mem[adr_aligned+1], mem[adr_aligned]};
			end else begin
				instr_rdata_o <= 32'h00000000;  // NOP
			end
		end
	end

	initial begin
		$readmemh( FILE_NAME, mem );
	end

endmodule
