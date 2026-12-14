// **************************************************************************************
// Filename: gpio2.sv
// Project:
// Version: 1.0
// Date:
//
// Description:
//
// Dependencies:
//
// File content description:
// a gpio: 0->ctl 1->sts 4->out,8->in (others are reserved)
//		[0] ctl: {6'b0 (reserved), interrupt_enable, port_in enable}
//		[1] sts: {6'b0 (reserved), error, interrupt}
//		[2] rsv
//		[3] rsv
//		[4] out
//		[5] rsv
//		[6] rsv
//		[7] rsv
//		[8]  in
//		[9]  rsv
//		[10] rsv
//		[11] rsv
//		[12] rsv
//		[13] rsv
//		[14] rsv
//		[15] rsv
// **************************************************************************************

module gpio2
(
	input  logic clk,
	input  logic rst,
	input  logic cs,
    input  logic rd,
    input  logic wr,
	input  logic [3:0] data_be_i,
    input  logic [3:0] address,
    input  logic [31:0] datain,
    output logic [31:0] dataout,
    output logic data_valid_o,
	input  logic data_req_i,
	output logic data_gnt_o,
	output logic irq_o,
	input  logic irq_ack_i,
	input  logic [31:0] port_in,
	output logic [31:0] port_out
);

	reg [7:0] reg_cfg_ctl;
	reg [7:0] reg_cfg_sts;
	reg [31:0] reg_in;
	reg [31:0] reg_out;

	wire chg;
	wire err;

	// WR (registers)
	always @(posedge clk, rst) begin	// reg_cfg_ctl
		if (rst == 1'b1)
			reg_cfg_ctl <= {8{1'b1}};	// enabling all ports
		else if (cs == 1'b1 && wr == 1'b1 && data_be_i[0] == 1'b1 && address[3:2] == 2'b00)	// cfg_ctl : adr[0]
				reg_cfg_ctl <= datain[7:0];
	end
	always @(posedge clk, rst) begin	// reg_cfg_sts
		if (rst == 1'b1)
			reg_cfg_sts <= {8{1'b0}};
		else if (cs == 1'b1 && wr == 1'b1&& data_be_i[1] == 1'b1  && address[3:2] == 2'b00)	// sw, cfg_sts : adr[1]
			reg_cfg_sts <= ~datain[15:8] & reg_cfg_sts;
		else begin	// hw
			if (chg)
				reg_cfg_sts[0] <= 1'b1;
			if (err)
				reg_cfg_sts[1] <= 1'b1;
		end
	end
	always @(posedge clk, rst) begin	// reg_in
		if (rst == 1'b1) begin
			reg_in <= {32{1'b0}};
		end
		else begin
			if (reg_cfg_ctl[0] == 1'b1)
				reg_in <= port_in;
		end
	end
	always @(posedge clk, rst) begin	// reg_out
		if (rst == 1'b1) begin
			reg_out <= {32{1'b0}};
		end
		else if (cs == 1'b1 && wr == 1'b1 && address[3:2] == 2'b01) begin	// out : adr[4]
			if (data_be_i[0]) reg_out[7:0] 		<= datain[7:0];
			if (data_be_i[1]) reg_out[15:8]		<= datain[15:8];
			if (data_be_i[2]) reg_out[23:16]	<= datain[23:16];
			if (data_be_i[3]) reg_out[31:24]	<= datain[31:24];
		end
	end

	// RD (sequential circuits)
	always @(posedge clk or rst) begin
		if (rst)
			dataout <= 32'b0;
		else begin
			if (cs == 1'b1 && rd == 1'b1 && address[3:2] == 2'b00)	// cfg_sts -> {0,0,sts,ctl}
				dataout <= {16'b0,reg_cfg_sts,reg_cfg_ctl};
			else if (cs == 1'b1 && rd == 1'b1 && address[3:2] == 2'b10)	// in
				dataout <= reg_in;
			else if (cs == 1'b1 && rd == 1'b1 && address[3:2] == 2'b01)	// out
				dataout <= reg_out;
			else if (cs == 1'b1 && rd == 1'b1 && address[3:2] == 2'b11)	// reserved
				dataout <= 32'b0;
			else
				dataout <= 32'b0;
		end
	end

	// STS HW
	assign chg = (reg_in != port_in) ? 1'b1 : 1'b0;

	always @(posedge clk or posedge rst) begin
		if (rst) begin
			irq_o <= 1'b0;
		end else begin
			if (reg_cfg_ctl[1] == 1'b1 && chg == 1'b1) begin
				irq_o <= 1'b1;
			end else if (irq_ack_i == 1'b1) begin
				irq_o <= 1'b0;
			end
		end
	end

	assign err = (cs == 1'b1 && wr == 1'b1 && address[3:2] == 2'b10) ? 1'b1 : 1'b0;

    assign port_out = reg_out;

	always @(posedge clk or posedge rst) begin
		if (rst) begin
			data_valid_o <= 1'b0;
		end else begin
			if (data_req_i) begin
				data_valid_o <= 1'b1;
			end else begin
				data_valid_o <= 1'b0;
			end
		end
	end

	always @(rst or data_req_i) begin
		data_gnt_o <= 1'b0;
		if (rst) begin
			data_gnt_o <= 1'b0;
		end else begin
			data_gnt_o <= data_req_i;
		end
	end

endmodule
