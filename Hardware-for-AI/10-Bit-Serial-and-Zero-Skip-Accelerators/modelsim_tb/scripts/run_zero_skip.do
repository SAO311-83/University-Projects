transcript on

set ROOT [file normalize "C:/modelsim_questa_gam2_tb"]
set LIB_DIR [file normalize "$ROOT/work_zero_skip"]

cd "$ROOT"

puts "ROOT       = $ROOT"
puts "LIB_DIR    = $LIB_DIR"
puts "PE RTL     = $ROOT/rtl/bit_serial_pe.sv"
puts "SERIALIZER = $ROOT/rtl/zero_skip_serializer.sv"
puts "TESTBENCH  = $ROOT/tb/tb_zero_skip_unit.sv"

foreach f [list \
    "$ROOT/rtl/bit_serial_pe.sv" \
    "$ROOT/rtl/zero_skip_serializer.sv" \
    "$ROOT/tb/tb_zero_skip_unit.sv" \
    "$ROOT/waves/wave_zero_skip.do"] {
    if {![file exists $f]} {
        error "Required file not found: $f"
    }
}

file mkdir "$ROOT/output"

catch {quit -sim}

if {[file exists "$LIB_DIR"]} {
    file delete -force "$LIB_DIR"
}

vlib "$LIB_DIR"
vmap work "$LIB_DIR"

vlog -sv "$ROOT/rtl/bit_serial_pe.sv"
vlog -sv "$ROOT/rtl/zero_skip_serializer.sv"
vlog -sv "$ROOT/tb/tb_zero_skip_unit.sv"

vsim -voptargs=+acc \
     -wlf "$ROOT/output/zero_skip.wlf" \
     work.tb_zero_skip_unit

do "$ROOT/waves/wave_zero_skip.do"

run -all
wave zoom full

puts "Zero-Skip simulation finished."
puts "Waveform saved to: $ROOT/output/zero_skip.wlf"
