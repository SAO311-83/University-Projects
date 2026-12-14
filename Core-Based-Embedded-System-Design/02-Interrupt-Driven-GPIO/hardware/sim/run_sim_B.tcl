# Create and map the work library
if [file exists work] { vdel -all }
vlib work
vmap work work

# Compile all files listed in files.f
# -sv: enables SystemVerilog
# -f: reads from the file list
vlog -sv -f files.f -pedanticerrors -suppress 2577 -suppress 2583

# B: Core+inst_mem+data_mem -> new testbench
vsim -voptargs="+acc" -voptargs="-permissive" -G FPU=0 -G APU=0 \
		-G firmware="../sw/factorial_0.hex" \
		work.tb_cpu_mem

# Add waves (Optional)
# This will show you the top-level instances
# add wave -position insertpoint sim:/tb_cpu_mem/sys_cpu_mem/*
# add wave -position insertpoint sim:/tb_cpu_mem/sys_cpu_mem/cpu_i/core_i/id_stage_i/register_file_i/mem

# Run simulation
#run -all
