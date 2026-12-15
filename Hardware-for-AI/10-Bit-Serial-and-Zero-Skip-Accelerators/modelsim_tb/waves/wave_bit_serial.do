onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -divider {Clock / vector control}
add wave -noupdate -radix binary  sim:/tb_bit_serial_pe/clk
add wave -noupdate -radix decimal sim:/tb_bit_serial_pe/test_index
add wave -noupdate -radix decimal sim:/tb_bit_serial_pe/step
add wave -noupdate -radix decimal sim:/tb_bit_serial_pe/input_data
add wave -noupdate -radix hex     sim:/tb_bit_serial_pe/input_data
add wave -noupdate -radix decimal sim:/tb_bit_serial_pe/weight
add wave -noupdate -divider {Bit-serial signals}
add wave -noupdate -radix binary  sim:/tb_bit_serial_pe/serial_bit
add wave -noupdate -radix binary  sim:/tb_bit_serial_pe/sign_bit
add wave -noupdate -radix unsigned sim:/tb_bit_serial_pe/shift_amount
add wave -noupdate -divider {Accumulator}
add wave -noupdate -radix decimal sim:/tb_bit_serial_pe/expected_partial
add wave -noupdate -radix decimal sim:/tb_bit_serial_pe/accumulator
add wave -noupdate -radix decimal sim:/tb_bit_serial_pe/accumulator_next
add wave -noupdate -radix decimal sim:/tb_bit_serial_pe/expected_accumulator
TreeUpdate [SetDefaultTree]
configure wave -namecolwidth 260
configure wave -valuecolwidth 120
configure wave -timelineunits ns
update
