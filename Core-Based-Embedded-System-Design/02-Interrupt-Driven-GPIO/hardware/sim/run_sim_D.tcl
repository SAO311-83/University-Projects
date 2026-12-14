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
     -GFILE_NAME="../sw/memD.hex" \
     -GFPU=0 \
     -GAPU=0 \
     work.MatTB

# add wave -divider "TB Clock / Reset"
# add wave sim:/MatTB/clk_sys
# add wave sim:/MatTB/rst_sys_n

# add wave -divider "Matrix Stream Ports"
# add wave -radix unsigned sim:/MatTB/matrix_stream_in
# add wave -radix unsigned sim:/MatTB/matrix_stream_out
# add wave sim:/MatTB/peri_sync_in
# add wave sim:/MatTB/peri_sync_out
# add wave sim:/MatTB/peri_clk_in
# add wave sim:/MatTB/peri_clk_out

# add wave -divider "GPIO Matrix Bus"
# add wave sim:/MatTB/gpio_matrix_req
# add wave sim:/MatTB/gpio_matrix_gnt
# add wave sim:/MatTB/gpio_matrix_valid
# add wave -radix hex sim:/MatTB/gpio_matrix_rdata
# add wave sim:/MatTB/gpio_matrix_irq
# add wave -radix hex sim:/MatTB/gpio_matrix_ctl
# add wave -radix hex sim:/MatTB/gpio_matrix_sts
# add wave -radix unsigned sim:/MatTB/gpio_matrix_out_word

# add wave -divider "CPU Data Bus"
# add wave sim:/MatTB/DUT/data_req
# add wave sim:/MatTB/DUT/data_gnt
# add wave sim:/MatTB/DUT/data_rvalid
# add wave sim:/MatTB/DUT/data_we
# add wave -radix hex sim:/MatTB/DUT/data_addr
# add wave -radix hex sim:/MatTB/DUT/data_wdata
# add wave -radix hex sim:/MatTB/DUT/data_rdata

run -all
