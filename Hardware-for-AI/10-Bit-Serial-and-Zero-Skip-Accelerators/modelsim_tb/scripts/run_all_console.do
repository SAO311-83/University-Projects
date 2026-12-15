transcript on
set ROOT [file normalize [file join [file dirname [info script]] ..]]
file mkdir "$ROOT/output"

if {[file exists work]} { vdel -lib work -all }
vlib work
vmap work work
vlog -sv "$ROOT/rtl/bit_serial_pe.sv" "$ROOT/tb/tb_bit_serial_pe.sv"
vsim -c -wlf "$ROOT/output/bit_serial.wlf" work.tb_bit_serial_pe
run -all
quit -sim

if {[file exists work]} { vdel -lib work -all }
vlib work
vmap work work
vlog -sv "$ROOT/rtl/bit_serial_pe.sv" "$ROOT/rtl/zero_skip_serializer.sv" "$ROOT/tb/tb_zero_skip_unit.sv"
vsim -c -wlf "$ROOT/output/zero_skip.wlf" work.tb_zero_skip_unit
run -all
quit -sim

puts "Both simulations completed. See the transcript and output/*.wlf."
