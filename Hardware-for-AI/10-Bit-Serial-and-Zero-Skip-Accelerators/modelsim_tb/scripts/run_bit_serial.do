transcript on

set ROOT [file normalize "C:/modelsim_questa_gam2_tb"]
cd "$ROOT"

puts "ROOT = $ROOT"
puts "RTL  = $ROOT/rtl/bit_serial_pe.sv"
puts "TB   = $ROOT/tb/tb_bit_serial_pe.sv"

if {![file exists "$ROOT/rtl/bit_serial_pe.sv"]} {
    error "RTL file not found: $ROOT/rtl/bit_serial_pe.sv"
}

if {![file exists "$ROOT/tb/tb_bit_serial_pe.sv"]} {
    error "Testbench file not found: $ROOT/tb/tb_bit_serial_pe.sv"
}

if {![file exists "$ROOT/waves/wave_bit_serial.do"]} {
    error "Wave setup file not found: $ROOT/waves/wave_bit_serial.do"
}

file mkdir "$ROOT/output"

catch {quit -sim}

if {[file exists "$ROOT/work"]} {
    vdel -lib "$ROOT/work" -all
}

vlib "$ROOT/work"
vmap work "$ROOT/work"

vlog -sv "$ROOT/rtl/bit_serial_pe.sv"
vlog -sv "$ROOT/tb/tb_bit_serial_pe.sv"

vsim -voptargs=+acc \
     -wlf "$ROOT/output/bit_serial.wlf" \
     work.tb_bit_serial_pe

do "$ROOT/waves/wave_bit_serial.do"

run -all
wave zoom full

puts "Bit-Serial simulation finished."
puts "Waveform: $ROOT/output/bit_serial.wlf"
