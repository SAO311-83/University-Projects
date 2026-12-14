# Includes
+incdir+../cpu/cv32e40p/rtl/include

# Packages
../cpu/cv32e40p/rtl/include/cv32e40p_pkg.sv
../cpu/cv32e40p/rtl/include/cv32e40p_apu_core_pkg.sv
../cpu/cv32e40p/rtl/include/cv32e40p_fpu_pkg.sv
../cpu/cv32e40p/example_tb/core/include/perturbation_pkg.sv
../cpu/cv32e40p/bhv/include/cv32e40p_rvfi_pkg.sv
../cpu/cv32e40p/bhv/include/cv32e40p_tracer_pkg.sv
# Core RTL
../cpu/cv32e40p/rtl/cv32e40p_core.sv
../cpu/cv32e40p/rtl/cv32e40p_aligner.sv
../cpu/cv32e40p/rtl/cv32e40p_alu.sv
../cpu/cv32e40p/rtl/cv32e40p_alu_div.sv
../cpu/cv32e40p/rtl/cv32e40p_compressed_decoder.sv
../cpu/cv32e40p/rtl/cv32e40p_controller.sv
../cpu/cv32e40p/rtl/cv32e40p_cs_registers.sv
../cpu/cv32e40p/rtl/cv32e40p_decoder.sv
../cpu/cv32e40p/rtl/cv32e40p_ex_stage.sv
../cpu/cv32e40p/rtl/cv32e40p_hwloop_regs.sv
../cpu/cv32e40p/rtl/cv32e40p_id_stage.sv
../cpu/cv32e40p/rtl/cv32e40p_if_stage.sv
../cpu/cv32e40p/rtl/cv32e40p_load_store_unit.sv
../cpu/cv32e40p/rtl/cv32e40p_mult.sv
../cpu/cv32e40p/rtl/cv32e40p_prefetch_buffer.sv
../cpu/cv32e40p/rtl/cv32e40p_prefetch_controller.sv
../cpu/cv32e40p/rtl/cv32e40p_register_file_ff.sv
../cpu/cv32e40p/rtl/cv32e40p_sleep_unit.sv
../cpu/cv32e40p/rtl/cv32e40p_fifo.sv
../cpu/cv32e40p/rtl/cv32e40p_obi_interface.sv
../cpu/cv32e40p/rtl/cv32e40p_int_controller.sv
../cpu/cv32e40p/rtl/cv32e40p_popcnt.sv
../cpu/cv32e40p/rtl/cv32e40p_ff_one.sv
../cpu/cv32e40p/rtl/cv32e40p_top.sv
# Simulation helpers
../cpu/cv32e40p/bhv/cv32e40p_sim_clock_gate.sv
# Testbench
#../cpu/cv32e40p/example_tb/core/cv32e40p_tb_subsystem.sv
## Memory models and TB helpers
#../cpu/cv32e40p/example_tb/core/dp_ram.sv
#../cpu/cv32e40p/example_tb/core/riscv_gnt_stall.sv
#../cpu/cv32e40p/example_tb/core/riscv_rvalid_stall.sv
#../cpu/cv32e40p/example_tb/core/amo_shim.sv
#../cpu/cv32e40p/example_tb/core/mm_ram.sv
#../cpu/cv32e40p/example_tb/core/cv32e40p_random_interrupt_generator.sv
#../cpu/cv32e40p/example_tb/core/tb_top.sv
#
# Part 2 Memory files
../memory/instr_memory.sv
../memory/data_memory.sv
#../system_cpu_mem.sv
#../tb_cpu_mem.sv

# Part 3 GPIO
../io/gpio2.sv
../system_cpu_mem_io.sv
../tb_cpu_mem_gpio.sv

# Part 4 MAT
#../io/gpio_mat/counter.sv
#../io/gpio_mat/buffer_2port.sv
#../io/gpio_mat/gpio_mat.sv
#../system_cpu_mem_iomat.sv
#../tb_cpu_mem_iomat.sv
