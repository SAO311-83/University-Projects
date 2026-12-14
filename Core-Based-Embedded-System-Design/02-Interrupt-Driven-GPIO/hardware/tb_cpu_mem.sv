// **************************************************************************************
// Filename: tb_cpu_mem.sv
// Project: Processor Core
// Version: 1.0
// Date:
//
// Description: Part B
//
// Dependencies:
//
// File content description:
// tb for system: cpu(cv32e40p) + inst_mem + data_mem
//
// **************************************************************************************

module tb_cpu_mem #(
    parameter firmware = "mem.hex"
);

  //`define TRACE_EXECUTION

	const time CLK_PHASE_HI = 5ns;
	const time CLK_PHASE_LO = 5ns;
	const time CLK_PERIOD = CLK_PHASE_HI + CLK_PHASE_LO;

	const time STIM_APPLICATION_DEL = CLK_PERIOD * 0.1;
	const time RESP_ACQUISITION_DEL = CLK_PERIOD * 0.9;
	const time RESET_DEL = STIM_APPLICATION_DEL;
	const int  RESET_WAIT_CYCLES = 4;

	// clock and reset for tb
	logic clk = 'b1;
	logic rst_n = 'b0;

	// fetch enable
	logic fetch_enable_i = 1'b1;

	// irq signals
	logic irq_ack;
	logic [4:0] irq_id_out;
	logic irq_software;
	logic irq_timer;
	logic irq_external;
	logic [15:0] irq_fast;

	logic core_sleep_o;
	integer cycle_count;
	reg flag = 0;
	// clock generation
	initial begin : clock_gen
	forever begin
	  #CLK_PHASE_HI clk = 1'b0;
	  #CLK_PHASE_LO clk = 1'b1;
	end
	end : clock_gen


	// reset generation
	initial begin : reset_gen
	rst_n = 1'b0;

	// wait a few cycles
	repeat (RESET_WAIT_CYCLES) begin
	  @(posedge clk);
	end

	// start running
	#RESET_DEL rst_n = 1'b1;
	if ($test$plusargs("verbose")) $display("reset deasserted", $time);

	end : reset_gen

	// set timing format
	initial begin : timing_format
	$timeformat(-9, 0, "ns", 9);
	end : timing_format


	// instantiate the system
	system_cpu_mem #(
		.ADDRESSWIDTH(12),
		.FILE_NAME(firmware),
		.BOOT_ADDR(0),		//'h180,
		.PULP_XPULP(0),
		.PULP_CLUSTER(0),
		.FPU(0),
		.ZFINX(0),
		.NUM_MHPMCOUNTERS(1),
		.DM_HALTADDRESS(32'h1A110800)
	) sys_cpu_mem (
	  .clk 		(clk),
	  .rst_n	(rst_n)
	);



	localparam int DATA_ADDR_WIDTH = 12;

	localparam logic [31:0] RESULT_CPU_ADDR = 32'h0000_1000;
	localparam logic [DATA_ADDR_WIDTH-1:0] RESULT_MEM_ADDR =
		RESULT_CPU_ADDR[DATA_ADDR_WIDTH-1:0];

	logic done = 1'b0;

	always @(posedge clk) begin
		if (!rst_n) begin
			cycle_count = 0;
			done = 1'b0;
		end
		else if (!done) begin
			cycle_count = cycle_count + 1;


			if (!$isunknown({
					sys_cpu_mem.data_mem.mem[RESULT_MEM_ADDR + 3],
					sys_cpu_mem.data_mem.mem[RESULT_MEM_ADDR + 2],
					sys_cpu_mem.data_mem.mem[RESULT_MEM_ADDR + 1],
					sys_cpu_mem.data_mem.mem[RESULT_MEM_ADDR + 0]
				})) begin

				done = 1'b1;

				$display("--------------------------------------------------");
				$display("Result memory bytes are valid!");
				$display("CPU Address      = 0x%08h", RESULT_CPU_ADDR);
				$display("Memory Address   = 0x%0h", RESULT_MEM_ADDR);

				$display("Stored Byte 0    = 0x%02h", sys_cpu_mem.data_mem.mem[RESULT_MEM_ADDR + 0]);
				$display("Stored Byte 1    = 0x%02h", sys_cpu_mem.data_mem.mem[RESULT_MEM_ADDR + 1]);
				$display("Stored Byte 2    = 0x%02h", sys_cpu_mem.data_mem.mem[RESULT_MEM_ADDR + 2]);
				$display("Stored Byte 3    = 0x%02h", sys_cpu_mem.data_mem.mem[RESULT_MEM_ADDR + 3]);

				$display("Stored Word      = 0x%08h", {
					sys_cpu_mem.data_mem.mem[RESULT_MEM_ADDR + 3],
					sys_cpu_mem.data_mem.mem[RESULT_MEM_ADDR + 2],
					sys_cpu_mem.data_mem.mem[RESULT_MEM_ADDR + 1],
					sys_cpu_mem.data_mem.mem[RESULT_MEM_ADDR + 0]
				});

				$display("Cycle count      = %0d", cycle_count);
				$display("Execution time   = %0d ns", cycle_count * 10);
				$display("Execution time   = %0.3f us", (cycle_count * 10.0) / 1000.0);
				$display("--------------------------------------------------");

				$stop;
			end
		end
	end
endmodule
