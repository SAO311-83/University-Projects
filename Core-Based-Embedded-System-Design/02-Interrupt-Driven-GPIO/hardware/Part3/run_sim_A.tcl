# Create and map the work library
if [file exists work] { vdel -all }
vlib work
vmap work work

# Compile all files listed in files.f
# -sv: enables SystemVerilog
# -f: reads from the file list
vlog -sv -f files.f -pedanticerrors -suppress 2577 -suppress 2583

# Optimize and Load Simulation
# Parameter FPU=0 and APU=0 disables those modules internally

# A: cv32e40p/example_tb/core/tb_top
vsim -voptargs="+acc" -permissive -G FPU=0 -G APU=0 \
		-G TRACER_ENABLE=0 \
		+firmware=../sw/factorial_0.hex \
		work.tb_top
# Add waves (Optional)
# This will show you the top-level instances
add wave -position insertpoint sim:/tb_top/testharness_i/cv32e40p_top_i/core_i/*

# Run simulation
#run -all
