// **************************************************************************************
// Filename: system_cpu_mem.sv
// Project: Processor Core
// Version: 1.0
// Date:
//
// Description: Part B
//
// Dependencies:
//
// File content description:
// a simple system: cpu(cv32e40p) + inst_mem + data_mem
//
// **************************************************************************************

module system_cpu_mem #(
    parameter ADDRESSWIDTH = 13,
	parameter FILE_NAME = "mem.hex",
    parameter BOOT_ADDR = 0,//'h180,
    parameter PULP_XPULP = 0,
    parameter PULP_CLUSTER = 0,
    parameter FPU = 0,
    parameter ZFINX = 0,
    parameter NUM_MHPMCOUNTERS = 1,
    parameter DM_HALTADDRESS = 32'h1A110800
)
(
    input logic clk,
    input logic rst_n
);

	// fetch enable
	logic fetch_enable_i = 1'b1;

	// signals connecting core to memory
	logic instr_req;
	logic instr_gnt;
	logic instr_rvalid;
	logic [31:0] instr_addr;
	logic [31:0] instr_rdata;

	logic data_req;
	logic data_gnt;
	logic data_rvalid;
	logic [31:0] data_addr;
	logic data_we;
	logic [3:0] data_be;
	logic [31:0] data_rdata;
	logic [31:0] data_wdata;

	// irq signals
	logic irq_ack;
	logic [4:0] irq_id_out;
	logic irq_software = 1'b0;
	logic irq_timer = 1'b0;
	logic irq_external = 1'b0;
	logic [15:0] irq_fast = 16'b0;

	logic core_sleep_o;

	logic cs_inst_mem, cs_data_mem;


	// cpu core
	cv32e40p_top #(
	  //.PULP_XPULP      (PULP_XPULP),
	  //.PULP_CLUSTER    (PULP_CLUSTER),
	  .FPU             (FPU),
	  .FPU_ADDMUL_LAT  (0),
	  .FPU_OTHERS_LAT  (0),
	  .ZFINX           (ZFINX),
	  .NUM_MHPMCOUNTERS(NUM_MHPMCOUNTERS)
	) cpu_i (
	  .clk_i (clk),
	  .rst_ni(rst_n),

	  .pulp_clock_en_i(1'b1),
	  .scan_cg_en_i   (1'b0),

	  .boot_addr_i        (BOOT_ADDR),
	  .mtvec_addr_i       (32'h0),
	  .dm_halt_addr_i     (DM_HALTADDRESS),
	  .hart_id_i          (32'h0),
	  .dm_exception_addr_i(32'h0),

	  .instr_addr_o  (instr_addr),
	  .instr_req_o   (instr_req),
	  .instr_rdata_i (instr_rdata),
	  .instr_gnt_i   (instr_gnt),
	  .instr_rvalid_i(instr_rvalid),

	  .data_addr_o  (data_addr),
	  .data_wdata_o (data_wdata),
	  .data_we_o    (data_we),
	  .data_req_o   (data_req),
	  .data_be_o    (data_be),
	  .data_rdata_i (data_rdata),
	  .data_gnt_i   (data_gnt),
	  .data_rvalid_i(data_rvalid),

	  .irq_i    ({irq_fast, 4'b0, irq_external, 3'b0, irq_timer, 3'b0, irq_software, 3'b0}),
	  .irq_ack_o(irq_ack),
	  .irq_id_o (irq_id_out),

	  .debug_req_i      (1'b0),
	  .debug_havereset_o(),
	  .debug_running_o  (),
	  .debug_halted_o   (),

	  .fetch_enable_i(fetch_enable_i),
	  .core_sleep_o  (core_sleep_o)
	);

	// instruction memory
		// chip select logic
	assign cs_inst_mem = instr_req &&
	                     (instr_addr >= 32'h0000_0000) &&
	                     (instr_addr <= 32'h0000_0FFF);

	assign cs_data_mem = data_req &&
	                     (data_addr >= 32'h0000_1000) &&
	                     (data_addr <= 32'h0000_1FFF);


	// instruction memory
	instr_memory #(
	  .ADDRESSWIDTH(ADDRESSWIDTH),
	  .FILE_NAME(FILE_NAME)
	) inst_mem (
	  .clk 				(clk),
	  .rst_n			(rst_n),
	  .instr_addr_i 	(instr_addr),
	  .instr_req_i		(cs_inst_mem),
	  .instr_rdata_o	(instr_rdata),
	  .instr_gnt_o  	(instr_gnt),
	  .instr_rvalid_o	(instr_rvalid)
	 );


	// data memory
	data_memory #(
	  .ADDRESSWIDTH(ADDRESSWIDTH)
	) data_mem (
	  .clk 			(clk),
	  .rst_n		(rst_n),
	  .data_addr_i  (data_addr),
	  .data_wdata_i (data_wdata),
	  .data_we_i    (data_we),
	  .data_req_i   (cs_data_mem),
	  .data_be_i    (data_be),
	  .data_rdata_o (data_rdata),
	  .data_gnt_o   (data_gnt),
	  .data_rvalid_o(data_rvalid)
	 );

endmodule
