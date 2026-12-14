quit -sim

if {[file exists vsim.wlf]} {
    catch {file delete -force vsim.wlf}
}

if {[file exists work]} {
    vdel -all
}

vlib work
vmap work work

vlog -sv -f files.f -pedanticerrors -suppress 2577 -suppress 2583

vsim -voptargs="+acc" -voptargs="-permissive" \
     -Gfirmware="../sw/mem.hex" \
     work.tb_cpu_mem_gpio

# ------------------------------------------------------------
# Add useful waves automatically
# ------------------------------------------------------------

# add wave -divider "TB Ports"
# add wave sim:/tb_cpu_mem_gpio/clk
# add wave sim:/tb_cpu_mem_gpio/rst_n
# add wave -radix unsigned sim:/tb_cpu_mem_gpio/tb_port_in
# add wave -radix hex      sim:/tb_cpu_mem_gpio/tb_port_out

# add wave -divider "GPIO Debug Wires"
# add wave -radix unsigned sim:/tb_cpu_mem_gpio/gpio_input_value
# add wave -radix hex      sim:/tb_cpu_mem_gpio/gpio_output_value
# add wave                  sim:/tb_cpu_mem_gpio/gpio_selected_req
# add wave                  sim:/tb_cpu_mem_gpio/gpio_grant
# add wave                  sim:/tb_cpu_mem_gpio/gpio_response_vld
# add wave                  sim:/tb_cpu_mem_gpio/gpio_write_enable
# add wave -radix hex      sim:/tb_cpu_mem_gpio/gpio_addr
# add wave -radix hex      sim:/tb_cpu_mem_gpio/gpio_wdata
# add wave -radix hex      sim:/tb_cpu_mem_gpio/gpio_read_data

# add wave -divider "GPIO Internal Registers"
# add wave -radix hex sim:/tb_cpu_mem_gpio/gpio_ctrl_reg
# add wave -radix hex sim:/tb_cpu_mem_gpio/gpio_status_reg
# add wave -radix hex sim:/tb_cpu_mem_gpio/gpio_in_reg
# add wave -radix hex sim:/tb_cpu_mem_gpio/gpio_out_reg

# add wave -divider "Interrupt"
# add wave sim:/tb_cpu_mem_gpio/cpu_irq_line
# add wave sim:/tb_cpu_mem_gpio/cpu_irq_ack
# add wave sim:/tb_cpu_mem_gpio/dut/irq_id_out

# add wave -divider "CPU Data Bus"
# add wave sim:/tb_cpu_mem_gpio/dut/data_req
# add wave sim:/tb_cpu_mem_gpio/dut/data_gnt
# add wave sim:/tb_cpu_mem_gpio/dut/data_rvalid
# add wave sim:/tb_cpu_mem_gpio/dut/data_we
# add wave -radix hex sim:/tb_cpu_mem_gpio/dut/data_addr
# add wave -radix hex sim:/tb_cpu_mem_gpio/dut/data_wdata
# add wave -radix hex sim:/tb_cpu_mem_gpio/dut/data_rdata

run -all
