# Create and map the work library
if {[file exists work]} {
    vdel -lib work -all
}

vlib work
vmap work work

# Compile all files listed in files.f
vlog -reportprogress 300 -sv -f files.f -pedanticerrors -suppress 2577 -suppress 2583

# Load simulation
# Our testbench top module is tb_cpu_mem_acc, not tb_top
vsim -voptargs="+acc" -permissive work.tb_cpu_mem_acc

# Add useful waves
add wave -r sim:/tb_cpu_mem_acc/*
add wave -r sim:/tb_cpu_mem_acc/SYS0/*
add wave -r sim:/tb_cpu_mem_acc/SYS0/CPU/*
add wave -r sim:/tb_cpu_mem_acc/SYS0/MEM/*
add wave -r sim:/tb_cpu_mem_acc/SYS0/ACC/*

# Run simulation
run 2 ms
