onbreak resume
onerror resume
vsim -voptargs=+acc work.filter_tb
add wave sim:/filter_tb/u_filterTB/clk
add wave sim:/filter_tb/u_filterTB/clk_enable
add wave sim:/filter_tb/u_filterTB/reset
add wave sim:/filter_tb/u_filterTB/filter_in
add wave sim:/filter_tb/u_filterTB/filter_out
add wave sim:/filter_tb/filter_out_ref
run -all
