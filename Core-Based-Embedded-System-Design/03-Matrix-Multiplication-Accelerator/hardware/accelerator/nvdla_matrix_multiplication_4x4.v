//*****************************************************************************/
//	Filename:		nvdla_matrix_multiplication_4x4.v
//	Project:		MCI-TOOLS
//  Version:		2.000
//	History:		-
//	Date:			19 May 2026
//	Authors:	 	Alireza, Sara, Rouja
//	Fist Author:    Alireza
//	Last Author: 	Alireza
//  Copyright (C) 2026 University of Teheran
//  This source file may be used and distributed without
//  restriction provided that this copyright statement is not
//  removed from the file and that any derivative work contains
//  the original copyright notice and the associated disclaimer.
//
//
//*****************************************************************************/
//	File content description:
//
//*****************************************************************************/
//	Programmer View:
//		Address 000-0FF : IA (256B)
//										000-03F : IA0
//										040-07F : IA1
//										080-0BF : IA2
//										0C0-0FF : IA3
//		Address 100-1FF : W  (256B)
//										100-10F : W00
//										110-11F : W01
//										120-12F : W02
//										130-13F : W03
//										140-14F : W10
//										150-15F : W11
//										160-16F : W12
//										170-17F : W13
//										180-18F : W20
//										190-19F : W21
//										1A0-1AF : W22
//										1B0-1BF : W23
//										1C0-1CF : W30
//										1D0-1DF : W31
//										1E0-1EF : W32
//										1F0-1FF : W33
//		Address 200-2FF : OA (256B)
//										200-23F : OA0		32-bit -> 16 data
//										240-27F : OA1
//										280-2BF : OA2
//										2C0-2FF : OA3
//		Address 300-EFF : Reserved
//		Address F00-F04 : OA (5B)
//		Address F05-FFF : Reserved
//
//	Configuration Space:
//		0	:	CFG_CTR [R,R,R,R,Accumulation Enable (AE), Soft Reset (SR), Interrupt Enable (IE), Start (S)]		- Control Register
//		1	:	STS_CTR [R,R,R,R,R,R, Idle (I), Done (D)]									- Status Register
//		2	:	M_MAX
//		3	:	K_MAX
//		4	:	N_MAX
//		5-F	:	reserved
//*****************************************************************************/

`define	IDLE			0
`define	COMP_START		1
`define	MAC_NEXT_K		2
`define	NEXT_N			3
`define	NEXT_M			4
`define	NEXT_M_IA_LOAD	5
`define	DONE        	6

module nvdla_matrix_multiplication_4x4 (
					clk,
					rst,
					datain_i,
                    dataout_o,
					address_i,
                    rd_i,
                    wr_i,
                    cs_i,
                    ready_o,
					interrupt
					);
	// Parameters: ---------------------------
	parameter WIDTH = 8;

	parameter ADR_WIDTH = 12;   // 4KB
	parameter IA_ADR_WIDTH = 6; // 256B: 4x  64B
	parameter W_ADR_WIDTH = 4;  // 256B: 16x 16B
	parameter OA_ADR_WIDTH = 6; // 256B: 4x  64B

	parameter NUM_COL = 4;	// N_s
	parameter NUM_ROW = 4;	// K_s

    parameter M_WIDTH = 6;	// M_MAX < 64 , M_MAX > 1 (both sides includes =) | Limited by Buffer size (IA)
    parameter K_WIDTH = 6;	// K_MAX < 64 , K_MAX > 4 (both sides includes =) | Limited by Buffer size (W) and N_MIN
    parameter N_WIDTH = 6;	// N_MAX < 64 , N_MAX > 4 (both sides includes =) | Limited by Buffer size (W) and K_MIN

	parameter ADDERTREE_LEVEL = 2;	// log2(NUM_ROW): 8 rows -> 3, 4 rows -> 2, 2 rows -> 1
	// Interface: ---------------------------
	input clk;
	input rst;

	input  [WIDTH-1:0] datain_i;
    output [WIDTH-1:0] dataout_o;
	input  [ADR_WIDTH-1:0] address_i;
	input  rd_i;
    input  wr_i;
    input  cs_i;
    output ready_o;
	output interrupt;

	// Signals ---------------------------
    // FSM
	reg [3:0] ps, ns;
    wire start;
    reg idle;
    reg done;
    reg ld_modified_cfg;
	// Counters
	reg [M_WIDTH-1:0] M;
    reg [K_WIDTH-1:0] K;
    reg [N_WIDTH-1:0] N;
	reg inc_m, inc_k, inc_n;
	reg rst_m, rst_k, rst_n;
	wire m_co, k_co, n_co;
	// Adress Generator (AG)
    // IA AG
	wire [IA_ADR_WIDTH-1:0] IA_adr_mem;
	wire [IA_ADR_WIDTH-1:0] address_i_ia;
	reg [IA_ADR_WIDTH-1:0] IA_adr;
	reg inc_ia_adr;
	reg rst_ia_adr;
	reg ld_ia_adr;
	reg [IA_ADR_WIDTH-1:0] IA_adr_Init;
	wire[IA_ADR_WIDTH-1:0] IA_adr_Init_K_MAX;
	reg rst_ia_adr_init;
	reg ld_ia_adr_init;
	// W AG
    wire [W_ADR_WIDTH-1:0] W_adr_mem;
	wire [W_ADR_WIDTH-1:0] address_i_w;
	reg [W_ADR_WIDTH-1:0] W_adr;
	reg inc_w_adr;
	reg rst_w_adr;
	// OA AG
    wire [OA_ADR_WIDTH-1:0] OA_adr_mem;
	wire [OA_ADR_WIDTH-1:0] address_i_oa;
	reg [OA_ADR_WIDTH-1:0] OA_adr;
	reg inc_oa_adr;
	reg rst_oa_adr;
    // Memories of IA, W, OA
    reg en_ia_buf_fsm, wr_ia_buf_fsm, rd_ia_buf_fsm;
    reg en_w_buf_fsm, wr_w_buf_fsm, rd_w_buf_fsm;
	wire [NUM_ROW-1:0] en_ia_buf;
	wire [NUM_ROW*NUM_COL-1:0] en_w_buf;
	wire [NUM_COL-1:0] en_oa_buf;
    reg en_oa_buf_fsm, rd_oa_buf_fsm, wr_oa_buf_fsm;
	wire wr_oa_buf, rd_oa_buf;
    // buffer outs
	wire signed [WIDTH-1:0] W_data_ij[0:NUM_ROW-1][0:NUM_COL-1];
    wire signed [WIDTH-1:0] IA_data_i[0:NUM_ROW-1];
    // Mul & Adder signals
    wire signed [2*WIDTH-1:0] mul_dataout_ij[0:NUM_ROW-1][0:NUM_COL-1];
    wire [32*NUM_ROW-1:0] adderTree_in_j[0:NUM_COL-1];
    wire [31:0] adderTree_out_j[0:NUM_COL-1];
    wire [31:0] adder_out_j[0:NUM_COL-1];
	wire [31:0] OA_dataout_j[0:NUM_COL-1];
	// Accumulator
	reg [31:0] acc_reg[0:NUM_COL-1];
	reg rst_acc;
	reg init_acc;
	reg ld_acc;
	wire acc_en;
	reg ld_acc_reg;
    // CFG Registers
    reg [7:0] CFG_CTR;
    reg [7:0] CFG_STS;
    reg [7:0] CFG_M_MAX;
    reg [7:0] CFG_K_MAX;
    reg [7:0] CFG_N_MAX;
    // Intermediate Registers
    reg [5:0] M_MAX_DEC;    // CFG_M_MAX - 1
    reg [5:0] K_MAX_DIV;    // CFG_K_MAX / NUM_ROW - 1
    reg [5:0] N_MAX_DIV;    // CFG_N_MAX / NUM_COL - 1
	reg [11:0] K_MAX_X_N_MAX;    // CFG_N_MAX / NUM_COL - 1
	// cs - address decoder
	wire cs_ia;			  // one of ia buffer is selected (ia in memory-mapped region)
	wire [1:0] cs_ia_num; // encoded ia buffer number
	wire [3:0] cs_ia_buf; // select one of ia buffers (one-hot)
	wire cs_w;
	wire [3:0] cs_w_num;
	wire [15:0] cs_w_buf;
	wire cs_oa;
	wire [1:0] cs_oa_num;
	wire [3:0] cs_oa_buf;
	wire cs_cfg_ctr;
	wire cs_cfg_sts;
	wire cs_cfg_m;
	wire cs_cfg_k;
	wire cs_cfg_n;
	// dataout
	wire [31:0] dataout_oa_32;
	wire [WIDTH-1:0] dataout_oa_8;

	// Controller ------------------------------------

	// FSM_SEQ
	always @(posedge clk) begin
		if (rst)
			ps <= `IDLE;
		else
			ps <= ns;
	end
	// FSM COMB: ns
	always @(ps, start, k_co, n_co, m_co) begin
		ns = `IDLE;
		case(ps)
			`IDLE: begin
				if (start) begin
					ns = `COMP_START;
				end
				else
					ns = `IDLE;
			end
			`COMP_START: begin
				ns = `MAC_NEXT_K;
			end
			`MAC_NEXT_K: begin
				if (!k_co) begin
					ns = `MAC_NEXT_K;
				end
				else begin
					ns = `NEXT_N;
				end
			end
			`NEXT_N: begin
				if (!n_co) begin
					ns = `MAC_NEXT_K;
				end
				else begin
					ns = `NEXT_M;
				end
			end
			`NEXT_M: begin
				if (!m_co) begin
					ns = `NEXT_M_IA_LOAD;
				end
				else begin
					ns = `DONE;
				end
			end
			`NEXT_M_IA_LOAD: begin
				ns = `MAC_NEXT_K;
			end
            `DONE: begin
				ns = `IDLE;
			end
			default:	ns = `IDLE;
		endcase
	end
    // FSM COMB: outputs
	always @(ps, acc_en) begin
		idle = 0; done = 0; ld_modified_cfg = 0;
		inc_m = 0; inc_k = 0; inc_n = 0;
		rst_m = 0; rst_k = 0; rst_n = 0;
		rst_ia_adr = 0; inc_ia_adr = 0; ld_ia_adr = 0;
		rst_ia_adr_init = 0; ld_ia_adr_init = 0;
		rst_w_adr = 0; inc_w_adr = 0;
		rst_oa_adr = 0; inc_oa_adr = 0;
		en_w_buf_fsm = 0; wr_w_buf_fsm = 0; rd_w_buf_fsm = 0;
		en_ia_buf_fsm = 0; wr_ia_buf_fsm = 0; rd_ia_buf_fsm = 0;
        en_oa_buf_fsm = 0; wr_oa_buf_fsm = 0; rd_oa_buf_fsm = 0;
		rst_acc = 0; ld_acc = 0; init_acc = 0;

		case(ps)
			`IDLE: begin
				idle = 1;
				rst_m = 1; rst_k = 1; rst_n = 1;
				rst_ia_adr = 1;
                rst_ia_adr_init = 1;
				rst_w_adr = 1;
				rst_oa_adr = 1;
				rst_acc = 1;
			end
			`COMP_START: begin
                ld_modified_cfg = 1;
				if(acc_en) begin
					en_oa_buf_fsm = 1;
					rd_oa_buf_fsm = 1;
					init_acc = 1;
				end
			end
			`MAC_NEXT_K: begin
				inc_k = 1;

				en_ia_buf_fsm = 1;
				rd_ia_buf_fsm = 1;
				// en_oa_buf_fsm = 1;
				// wr_oa_buf_fsm = 1;
				// rd_oa_buf_fsm = 1;
				en_w_buf_fsm = 1;
				rd_w_buf_fsm = 1;

				inc_ia_adr = 1;
				inc_w_adr = 1;

				ld_acc = 1;		// new
			end
			`NEXT_N: begin
				inc_n = 1;
				rst_k = 1;

				ld_ia_adr = 1;
				inc_oa_adr = 1;

				en_oa_buf_fsm = 1;		// new
				wr_oa_buf_fsm = 1;		// new
				if(acc_en) begin		// new
					rd_oa_buf_fsm = 1;	// new
					init_acc = 1;		// new
				end else begin			// new
					rst_acc = 1;		// new
				end						// new
			end
			`NEXT_M: begin
				inc_m = 1;
				rst_n = 1;

				ld_ia_adr_init = 1;
				rst_w_adr = 1;
			end
			`NEXT_M_IA_LOAD: begin
				ld_ia_adr = 1;
			end
            `DONE: begin
				done = 1;
			end
		endcase
	end


	// ------------------ Datapath ------------------
	genvar i, j;
	// W_BUF:
	generate
		for (i=0; i<NUM_ROW; i=i+1) begin:W_ROW_BUFF
			for (j=0; j<NUM_COL; j=j+1) begin:W_COL_BUFF
				memory # (
                    .ADR_WIDTH(W_ADR_WIDTH), // 8 -> size = 2^8
                    .WIDTH(8)
                    )
                W_BUF_ij(
                    // Input interface
                    .clk(clk),
                    .rst(rst),
                    .datain(datain_i),
                    // tile interface
                    .en(en_w_buf[i*NUM_COL+j]),
                    .wr(wr_i),
                    .rd(rd_w_buf_fsm),
                    .adr(W_adr_mem),
                    .dataout(W_data_ij[i][j])
                    );

                assign en_w_buf[i*NUM_COL+j] = (idle) ? cs_w_buf[i*NUM_COL+j] : en_w_buf_fsm;
			end
		end
	endgenerate

	// IA_BUF:
	generate
		for (i=0; i<NUM_ROW; i=i+1) begin:IA_ROW_BUFF
			memory # (
                .ADR_WIDTH(IA_ADR_WIDTH),
                .WIDTH(8)
                 )
			IA_BUF_i(
                // Input interface
                .clk(clk),
                .rst(rst),
                .datain(datain_i),
                // tile interface
                .en(en_ia_buf[i]),
                .wr(wr_i),
                .rd(rd_ia_buf_fsm),
                .adr(IA_adr_mem),
                .dataout(IA_data_i[i])
                );

            assign en_ia_buf[i] = (idle) ? cs_ia_buf[i] : en_ia_buf_fsm;
		end
	endgenerate

	// Multiplier:
	generate
		for (i=0; i<NUM_ROW; i=i+1) begin:MUL_ROW
			for (j=0; j<NUM_COL; j=j+1) begin:MUL_COL
				assign mul_dataout_ij[i][j] = W_data_ij[i][j] * IA_data_i[i];
			end
		end
	endgenerate
	/* mul #(			.w_width(8),
					.act_width(16) )
		MUL		  (	.clk(clk),
					.rst(rst),
					.en(mul_en),
					.W(W_reg_data),			// W_data -> w_reg_daata
					.inAct({8'b0,IA_data}),	//.inAct({{8{IA_data[WIDTH-1]}},IA_data}),
					.outAct(mul_dataout) ); */


	// AdderTree:
	generate
		for (j=0; j<NUM_COL; j=j+1) begin:ADDERTREE_COL
			for (i=0; i<NUM_ROW; i=i+1) begin:ADDERTREE_INPUTS_ROW
				assign adderTree_in_j[j][(i+1)*32-1:i*32] = {{16{mul_dataout_ij[i][j][15]}}, mul_dataout_ij[i][j]};	// sign extention and cancantination
			end

			adder_tree #(	.WIDTH(32),
                .LEVEL(ADDERTREE_LEVEL) )			// level = 1 --> 2^1 = 2 inputs, level = 3 --> 2^3 = 8 inputs
            ADDERTREE_3 (
                .datains(adderTree_in_j[j]),
                .dataout(adderTree_out_j[j])
                );
		end
	endgenerate

	// Adder:
	generate
		for (j=0; j<NUM_COL; j=j+1) begin:ADDER_COL
			assign adder_out_j[j] = acc_reg[j] + adderTree_out_j[j];	// adder_out_j[j] = OA_dataout_j[j] + adderTree_out_j[j];
		end
	endgenerate
	//assign adder_out = acc_reg + {16'b0, mul_dataout};

	// Accumulator reg:
	generate
		for (j=0; j<NUM_COL; j=j+1) begin:ACC_COL
			always @(posedge clk) begin
				if (rst_acc)
					acc_reg[j] <= 0;
				else if (init_acc)
					acc_reg[j] <= OA_dataout_j[j];
				else if (ld_acc)
					acc_reg[j] <= adder_out_j[j];
			end
		end
	endgenerate

	// always @(posedge clk) begin		// pipeline reg
	// 	if (rst_acc)
	// 		ld_acc_reg <= 0;
	// 	else
	// 		ld_acc_reg <= ld_acc;
	// end

	// O_BUF:
	//assign OA_data = acc_reg;
	generate
		for (j=0; j<NUM_COL; j=j+1) begin:OA_COL_BUFF
			regfile #(
                .WIDTH(32), 				// memory -> regfile
				.ADR_WIDTH(OA_ADR_WIDTH)
                )
            OA_BUF_j (
                // Input interface
                .clk(clk),
                .rst(rst),
                // tile interface
                .en(en_oa_buf[j]),
                .wr(wr_oa_buf),
                .rd(rd_oa_buf),
                .adr(OA_adr_mem),
                .datain(acc_reg[j]),		// new
                // Output interface
                .dataout(OA_dataout_j[j])
                );

            assign en_oa_buf[j] = (idle) ? cs_oa_buf[j] : en_oa_buf_fsm;
		end
	endgenerate
    assign wr_oa_buf = (idle) ? wr_i : wr_oa_buf_fsm;
    assign rd_oa_buf = (idle) ? rd_i : rd_oa_buf_fsm;

	// --------------------------------------------------------------------------------------

	// FSM Counters:		IA[M][K] * W[K][N] = OA[M][N]

	// M counter
	always @(posedge clk) begin
		if (rst_m)
			M <= 0;
		else if (inc_m)
			M <= M + 1;
	end
	// K counter
	always @(posedge clk) begin
		if (rst_k)
			K <= 0;
		else if (inc_k)
			K <= K + 1;
	end
	// N counter
	always @(posedge clk) begin
		if (rst_n)
			N <= 0;
		else if (inc_n)
			N <= N + 1;
	end


	// comparators:
	comparator #(	.WIDTH(M_WIDTH))
		CMP_M   (	.datain_1(M),
					.datain_2(M_MAX_DEC),	// config_mem[0] = M_MAX - 1
					.eq(m_co) );
	comparator #(	.WIDTH(K_WIDTH))
		CMP_K   (	.datain_1(K),
					.datain_2(K_MAX_DIV),	// config_mem[1]/NUM_ROW - 1  = K_MAX/NUM_ROW - 1
					.eq(k_co) );
	comparator #(	.WIDTH(N_WIDTH))
		CMP_N   (	.datain_1(N),
					.datain_2(N_MAX_DIV),	// config_mem[2]/NUM_COL - 1 = N_MAX/NUM_COL - 1
					.eq(n_co) );

	// Write CFG_CTR:
	always @(posedge clk) begin
		if (rst)
			CFG_CTR <= 8'b0;
        else if (cs_cfg_ctr && wr_i)
            CFG_CTR <= datain_i;
		else if (done)
			CFG_CTR[0] <= 1'b0;
	end
	assign start = CFG_CTR[0];
	assign acc_en = CFG_CTR[3];
    // Write CFG_STS:
	always @(posedge clk) begin
		if (rst)
			CFG_STS <= 8'b0;
        else if (cs_cfg_sts && wr_i)
            CFG_STS <= ~datain_i & CFG_STS;
        else begin
            if (done)
                CFG_STS[0] <= 1;
            if (idle)
                CFG_STS[1] <= 1;
        end
	end
    // Write CFG_M_MAX:
	always @(posedge clk) begin
		if (rst)
			CFG_M_MAX <= 8'b0;
        else if (cs_cfg_m && wr_i)
            CFG_M_MAX <= datain_i;
	end
    // Write CFG_K_MAX:
	always @(posedge clk) begin
		if (rst)
			CFG_K_MAX <= 8'b0;
        else if (cs_cfg_k && wr_i)
            CFG_K_MAX <= datain_i;
	end
    // Write CFG_N_MAX:
	always @(posedge clk) begin
		if (rst)
			CFG_N_MAX <= 8'b0;
        else if (cs_cfg_n && wr_i)
            CFG_N_MAX <= datain_i;
	end

    // Write M_MAX_DEC:
	always @(posedge clk) begin
		if (rst)
			M_MAX_DEC <= 8'b0;
        else if (ld_modified_cfg)
            M_MAX_DEC <= CFG_M_MAX - 1;
	end
    // Write K_MAX_DIV:
	always @(posedge clk) begin
		if (rst)
			K_MAX_DIV <= 6'b0;
        else if (ld_modified_cfg)
            K_MAX_DIV <= (CFG_K_MAX >> 2) - 1;
	end
    // Write N_MAX_DIV:
	always @(posedge clk) begin
		if (rst)
			N_MAX_DIV <= 6'b0;
        else if (ld_modified_cfg)
            N_MAX_DIV <= (CFG_N_MAX >> 2) - 1;
	end
	// Write K_MAX_X_N_MAX:
	always @(posedge clk) begin
		if (rst)
			K_MAX_X_N_MAX <= 12'b0;
        else if (ld_modified_cfg)
            K_MAX_X_N_MAX <= CFG_K_MAX * CFG_N_MAX;
	end

    // Address Decoder
	// IA Buffer cs:
	assign cs_ia = (address_i[11:8] == 4'b0000 && cs_i == 1'b1) ? 1'b1 : 1'b0;
	assign {cs_ia_num, address_i_ia} =	address_i[7:0];
	decoder_2to4
		DEC_CS_IA (
            .en(cs_ia),
			.datain(cs_ia_num),
            .dataout(cs_ia_buf)
            );

    // W Buffer cs:
	assign cs_w = (address_i[11:8] == 4'b0001 && cs_i == 1'b1) ? 1'b1 : 1'b0;
	assign {cs_w_num, address_i_w}  = address_i[7:0];
    decoder_4to16
		DEC_CS_W (
			.en(cs_w),
            .datain(cs_w_num),
            .dataout(cs_w_buf)
            );
    // OA Buffer cs:
	assign cs_oa = (address_i[11:8] == 4'b0010 && cs_i == 1'b1) ? 1'b1 : 1'b0;
	assign {cs_oa_num, address_i_oa} =	address_i[7:0];
	decoder_2to4
		DEC_CS_OA (
            .en(cs_oa),
			.datain(cs_oa_num),
            .dataout(cs_oa_buf)
            );
	// CFG cs
	assign cs_cfg_ctr = (address_i[11:0] == 12'hF00 && cs_i == 1'b1) ? 1'b1 : 1'b0;
	assign cs_cfg_sts = (address_i[11:0] == 12'hF01 && cs_i == 1'b1) ? 1'b1 : 1'b0;
	assign cs_cfg_m   = (address_i[11:0] == 12'hF02 && cs_i == 1'b1) ? 1'b1 : 1'b0;
	assign cs_cfg_k   = (address_i[11:0] == 12'hF03 && cs_i == 1'b1) ? 1'b1 : 1'b0;
	assign cs_cfg_n   = (address_i[11:0] == 12'hF04 && cs_i == 1'b1) ? 1'b1 : 1'b0;

	// Address Generator: ---------------------------------------------------------------------------
															// assign H = P*1 - 0 + R;
															// assign W = Q*1 - 0 + S;
	assign IA_adr_mem = (idle) ? address_i_ia : IA_adr;		// H * W_MAX + {8'b0,W};
	assign W_adr_mem =  (idle) ? address_i_w  : W_adr; 		// K * R_MAX * S_MAX + R * S_MAX + S;
	assign OA_adr_mem = (idle) ? {2'b0,address_i_oa[5:2]} : OA_adr;		// K * P_MAX * Q_MAX + P * Q_MAX + Q;

	// modification is needed : end}

	// address counter (for W, IA, OA)

    // IA_adr counter (for IA): m,k
	always @(posedge clk) begin
		if (rst_ia_adr)							// rst
			IA_adr <= 0;
		 else if (ld_ia_adr)					// load
			IA_adr <= IA_adr_Init;
		else if (inc_ia_adr)					// inc
			IA_adr <= IA_adr + 1;
	end

	// IA_adr_init register (for IA)
	always @(posedge clk) begin
		if (rst_ia_adr_init)					// rst
			IA_adr_Init <= 0;
		 else if (ld_ia_adr_init)				// load
			IA_adr_Init <= IA_adr_Init_K_MAX;
	end
	assign IA_adr_Init_K_MAX = IA_adr_Init + K_MAX_DIV  ;	// load value -> adder, config_mem[3] = K_MAX

	// W_adr counter (for W-filter): k,n
	always @(posedge clk) begin
		if (rst_w_adr)					// rst
			W_adr <= 0;
		else if (inc_w_adr)				// inc
			W_adr <= W_adr + 1;
	end

	// OA_adr counter (for OA): m,n
	always @(posedge clk) begin
		if (rst_oa_adr)						// rst
			OA_adr <= 0;
		else if (inc_oa_adr)	// inc
			OA_adr <= OA_adr + 1;
	end
	 // ---------------------------------------------------------------------------

	assign ready_o = (ps==`IDLE) ? 1'b1 : 1'b0;

	assign dataout_oa_32 =	(en_oa_buf[0]) ? OA_dataout_j[0] :
							(en_oa_buf[1]) ? OA_dataout_j[1] :
							(en_oa_buf[2]) ? OA_dataout_j[2] :
							(en_oa_buf[3]) ? OA_dataout_j[3] : 32'b0;
	assign dataout_oa_8 = 	(address_i[1:0] == 2'b00) ? dataout_oa_32[7:0] :
							(address_i[1:0] == 2'b01) ? dataout_oa_32[15:8] :
							(address_i[1:0] == 2'b10) ? dataout_oa_32[23:16] : dataout_oa_32[31:24];
	assign dataout_o = 	(address_i[11:8] == 4'b0010 && cs_i == 1'b1 && rd_i == 1'b1) ? dataout_oa_8 :
						(cs_cfg_ctr && rd_i == 1'b1) ? CFG_CTR :
						(cs_cfg_sts && rd_i == 1'b1) ? CFG_STS :
						(cs_cfg_m && rd_i == 1'b1) ? CFG_M_MAX :
						(cs_cfg_k && rd_i == 1'b1) ? CFG_K_MAX :
						(cs_cfg_n && rd_i == 1'b1) ? CFG_N_MAX : {WIDTH{1'b0}};
	assign interrupt = (CFG_CTR[1]) ? CFG_STS[0] : 1'b0;
endmodule
