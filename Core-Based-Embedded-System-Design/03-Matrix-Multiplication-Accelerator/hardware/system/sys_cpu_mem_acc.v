// **************************************************************************************
// Filename: sys_cpu_mem_acc.v
// Project:
// Version: 1.0
// Date:
//
// Description:
//
// Dependencies:
//
// File content description:
// zero system: CPU + MEM + ACC
//
// **************************************************************************************

module sys_cpu_mem_acc
(
	input clk,
	input rst
);

	// CPU interface:
	// Core inputs
    wire [31:0] cpu_addr_unused;
	wire [7:0] cpu_read_data;
	wire [7:0] cpu_write_data;
	wire cpu_rd_en;
    wire cpu_wr_en;
	wire cpu_ready;
    reg [15:0] irq_platform_signals = 16'd0;
    wire irq_machine_external;
    reg irq_machine_timer = 1'b0;
    reg irq_machine_software = 1'b0;
    reg irq_user_external = 1'b0;
    reg irq_user_timer = 1'b0;
    reg irq_user_software = 1'b0;
    wire irq_processing_status;

    // MEM interface
    wire mem_ready;
    wire [7:0] mem_read_data_unused;
	wire [7:0] mem_write_data;
    wire mem_chip_select;

    // ACC interface
    wire acc_ready;
    wire [7:0] acc_read_data_unused;
	wire [7:0] acc_write_data;
    wire acc_chip_select;

	// SYS interface
	wire [31:0] sys_address;

	// Address decoding
	wire mem_addr_selected;
	wire acc_addr_selected;

	// Wire declarations for accelerator
	wire acc_interrupt_req;

	// Memory-mapped address decoding
	// MEM: addresses 0x00000000 - 0x00003FFF (16KB)
	// ACC: addresses 0x00004000 - 0x00004FFF (4KB)
	assign mem_addr_selected = (sys_address[31:14] == 18'b0) ? 1'b1 : 1'b0;
	assign acc_addr_selected = (sys_address[31:12] == 20'h00004) ? 1'b1 : 1'b0;

	// Chip select for MEM and ACC
	assign mem_chip_select = mem_addr_selected & (cpu_rd_en | cpu_wr_en);
	assign acc_chip_select = acc_addr_selected & (cpu_rd_en | cpu_wr_en);

	// Data output mux
	assign cpu_read_data = mem_chip_select ? mem_write_data :
						   acc_chip_select ? acc_write_data :
						   8'bz;

	// Ready signal mux
	assign cpu_ready = mem_chip_select ? mem_ready :
					   acc_chip_select ? acc_ready :
					   1'b1;

	// Connect accelerator interrupt to CPU
	assign irq_machine_external = acc_interrupt_req;

	// AFTAB Core Instantiation
	aftab_core #(.size(32)) CPU (
		.clk(clk),
		.rst(rst),
		.memReady(cpu_ready),
		.memDataIn(cpu_read_data),
		.memDataOut(cpu_write_data),
		.memRead(cpu_rd_en),
		.memWrite(cpu_wr_en),
		.memAddr(sys_address),
		.machineExternalInterrupt(irq_machine_external),
		.machineTimerInterrupt(irq_machine_timer),
		.machineSoftwareInterrupt(irq_machine_software),
		.userExternalInterrupt(irq_user_external),
		.userTimerInterrupt(irq_user_timer),
		.userSoftwareInterrupt(irq_user_software),
		.platformInterruptSignals(irq_platform_signals),
		.interruptProcessing(irq_processing_status)
	);

	// General Memory Instantiation (Instruction + Data Memory)
	general_memory #(
		.DATAWIDTH(8),
		.ADDRESSWIDTH(14),
		.FILE_NAME("../sw/mem.hex")
	) MEM (
		.clk(clk),
		.cs(mem_chip_select),
		.rd(cpu_rd_en),
		.wr(cpu_wr_en),
		.address(sys_address[13:0]),
		.datain(cpu_write_data),
		.dataout(mem_write_data),
		.ready(mem_ready)
	);

	// NVDLA Matrix Multiplication Accelerator Instantiation
	nvdla_matrix_multiplication_4x4 #(
		.WIDTH(8),
		.ADR_WIDTH(12),
		.IA_ADR_WIDTH(6),
		.W_ADR_WIDTH(4),
		.OA_ADR_WIDTH(6),
		.NUM_COL(4),
		.NUM_ROW(4),
		.M_WIDTH(6),
		.K_WIDTH(6),
		.N_WIDTH(6),
		.ADDERTREE_LEVEL(2)
	) ACC (
		.clk(clk),
		.rst(rst),
		.datain_i(cpu_write_data),
		.dataout_o(acc_write_data),
		.address_i(sys_address[11:0]),
		.rd_i(cpu_rd_en),
		.wr_i(cpu_wr_en),
		.cs_i(acc_chip_select),
		.ready_o(acc_ready),
		.interrupt(acc_interrupt_req)
	);

endmodule
