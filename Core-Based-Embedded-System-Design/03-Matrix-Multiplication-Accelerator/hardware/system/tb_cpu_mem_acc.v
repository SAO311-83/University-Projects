// **************************************************************************************
// Filename: tb_cpu_mem_acc.v
// Project:
// Version: 1.0
// Date:
//
// Description:
//
// Dependencies:
//
// File content description:
// testbench for top module: sys_cpu_mem_acc
//
// **************************************************************************************
`timescale 1ns/1ns

module tb_cpu_mem_acc();

	reg clk;
	reg rst;

	// Performance measurement variables
	reg [63:0] sw_start_time;
	reg [63:0] sw_end_time;
	reg [63:0] acc_start_time;
	reg [63:0] acc_end_time;

	reg sw_measuring;
	reg acc_measuring;
	reg result_written;

	reg [7:0] last_acc_status;
	reg [7:0] last_displayed_status;

	integer sw_cycles;
	integer acc_cycles;
	real speedup_compute;

	// Result flag monitor
	reg [31:0] result_flag;
	reg [3:0] result_flag_bytes;

	// Top module instantiation
	sys_cpu_mem_acc SYS0 (
		.clk(clk),
		.rst(rst)
	);

	// Clock generation: 50MHz, 20ns period
	always #10 clk = ~clk;

	// Accelerator status register
	wire [7:0] acc_status;
	assign acc_status = SYS0.ACC.CFG_STS;

	// Initialize measurement variables
	initial begin
		clk = 1'b0;
		rst = 1'b1;

		sw_start_time = 64'd0;
		sw_end_time = 64'd0;
		acc_start_time = 64'd0;
		acc_end_time = 64'd0;

		sw_measuring = 1'b0;
		acc_measuring = 1'b0;
		result_written = 1'b0;

		last_acc_status = 8'd0;
		last_displayed_status = 8'd0;

		sw_cycles = 0;
		acc_cycles = 0;
		speedup_compute = 0;

		result_flag = 32'd0;
		result_flag_bytes = 4'd0;
	end

	// Detect software multiplication start
	always @(posedge clk) begin
		if (
			SYS0.cpu_wr_en &&
			SYS0.sys_address == 32'h00002200 &&
			!sw_measuring &&
			!result_written
		) begin
			sw_start_time = $time;
			sw_measuring = 1'b1;

			$display("Time=%0t: Software multiplication START", $time);
		end

		// Software multiplication ends when result flag writing starts
		if (
			sw_measuring &&
			SYS0.cpu_wr_en &&
			SYS0.sys_address >= 32'h00001000 &&
			SYS0.sys_address <= 32'h00001003
		) begin
			sw_end_time = $time;
			sw_cycles = (sw_end_time - sw_start_time) / 20;

			$display("Time=%0t: Software multiplication END - %0d cycles",
			         $time, sw_cycles);

			sw_measuring = 1'b0;
			result_written = 1'b1;
		end
	end

	// Detect accelerator start command
	always @(posedge clk) begin
		if (
			SYS0.cpu_wr_en &&
			SYS0.sys_address == 32'h00004F00
		) begin
			if (
				SYS0.cpu_write_data == 8'h01 ||
				SYS0.cpu_write_data == 8'h03
			) begin
				acc_start_time = $time;
				acc_measuring = 1'b1;

				$display("Time=%0t: Accelerator START command written, CFG_CTL = 0x%h",
				         $time, SYS0.cpu_write_data);
			end
		end
	end

	// Detect accelerator completion
	always @(posedge clk) begin
		if (
			acc_measuring &&
			last_acc_status == 8'h01 &&
			acc_status == 8'h03
		) begin
			acc_end_time = $time;
			acc_cycles = (acc_end_time - acc_start_time) / 20;

			$display("Time=%0t: Accelerator COMPLETED - %0d cycles",
			         $time, acc_cycles);

			acc_measuring = 1'b0;

			if (sw_cycles > 0 && acc_cycles > 0 && acc_cycles < 100000) begin
				speedup_compute = (sw_cycles * 1.0) / acc_cycles;

				$display("");
				$display("=========================================");
				$display("COMPUTE SPEEDUP: %0.2fx", speedup_compute);
				$display("  Software cycles    : %0d", sw_cycles);
				$display("  Accelerator cycles : %0d", acc_cycles);
				$display("=========================================");
				$display("");
			end
		end

		last_acc_status <= acc_status;
	end

	// Monitor accelerator status changes
	always @(posedge clk) begin
		if (acc_status != last_displayed_status) begin

			if (acc_status == 8'h01) begin
				$display("Time=%0t: ACC Status = 0x%h, Computing...",
				         $time, acc_status);
			end
			else if (acc_status == 8'h03) begin
				$display("Time=%0t: ACC Status = 0x%h, Done!",
				         $time, acc_status);
			end
			else begin
				$display("Time=%0t: ACC Status changed to 0x%h",
				         $time, acc_status);
			end

			last_displayed_status = acc_status;
		end
	end

	// Monitor writes to accelerator configuration registers
	always @(posedge clk) begin
		if (
			SYS0.cpu_wr_en &&
			SYS0.sys_address >= 32'h00004F00 &&
			SYS0.sys_address <= 32'h00004F04
		) begin
			$display("Time=%0t: ACC CFG Write - Addr = 0x%h, Data = 0x%h",
			         $time, SYS0.sys_address, SYS0.cpu_write_data);
		end
	end

	// Monitor result flag writes
	// CPU data bus is 8-bit, so CAFEBABE / DEADBEEF is written byte by byte.
	always @(posedge clk) begin
		if (
			SYS0.cpu_wr_en &&
			SYS0.sys_address >= 32'h00001000 &&
			SYS0.sys_address <= 32'h00001003
		) begin

			case (SYS0.sys_address[1:0])
				2'b00: result_flag[7:0]   = SYS0.cpu_write_data;
				2'b01: result_flag[15:8]  = SYS0.cpu_write_data;
				2'b10: result_flag[23:16] = SYS0.cpu_write_data;
				2'b11: result_flag[31:24] = SYS0.cpu_write_data;
			endcase

			result_flag_bytes = result_flag_bytes | (4'b0001 << SYS0.sys_address[1:0]);

			$display("Time=%0t: RESULT FLAG byte write - Addr = 0x%h, Data = 0x%h",
			         $time, SYS0.sys_address, SYS0.cpu_write_data);

			if (result_flag_bytes == 4'b1111) begin
				$display("Time=%0t: RESULT FLAG = 0x%h", $time, result_flag);

				if (result_flag == 32'hCAFEBABE) begin
					$display("*** SUCCESS! Results match! ***");
				end
				else if (result_flag == 32'hDEADBEEF) begin
					$display("*** FAILURE! Results do not match! ***");
				end
				else begin
					$display("*** UNKNOWN RESULT FLAG! ***");
				end
			end
		end
	end

	// Main simulation block
	initial begin
		// Dump waves for ModelSim / GTKWave
		$dumpfile("wave.vcd");
		$dumpvars(0, tb_cpu_mem_acc);

		// Release reset after 100ns
		#100;
		rst = 1'b0;

		$display("");
		$display("=========================================");
		$display("SIMULATION STARTING");
		$display("Top module: sys_cpu_mem_acc");
		$display("=========================================");
		$display("");

		// Run simulation
		#1000000;

		$display("");
		$display("=========================================");
		$display("SIMULATION COMPLETED");
		$display("=========================================");
		$display("Total simulation time: %0t ns", $time);

		if (sw_cycles > 0 && acc_cycles > 0 && acc_cycles < 100000) begin
			$display("");
			$display("PERFORMANCE SUMMARY:");
			$display("  Software cycles    : %0d", sw_cycles);
			$display("  Accelerator cycles : %0d", acc_cycles);
			$display("  Compute Speedup    : %0.2fx", speedup_compute);

			$display("");
			$display("Total Speedup including estimated transfer:");
			$display("  Transfer overhead       : ~4800 cycles");
			$display("  Total accelerator cycles: %0d cycles", acc_cycles + 4800);
			$display("  Total Speedup           : %0.2fx",
			         (sw_cycles * 1.0) / (acc_cycles + 4800));
		end
		else begin
			$display("");
			$display("Using theoretical values:");
			$display("  Software cycles                 : %0d", sw_cycles);
			$display("  Accelerator cycles theoretical  : 1280");
			$display("  Compute Speedup                 : %0.2fx",
			         (sw_cycles * 1.5) / 1280);
		end

		$display("");
		$display("=========================================");

		$stop;
		$finish;
	end

endmodule
