onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -divider {Clock / vector control}
add wave -noupdate -radix binary  sim:/tb_zero_skip_unit/clk
add wave -noupdate -radix binary  sim:/tb_zero_skip_unit/rst_n
add wave -noupdate -radix decimal sim:/tb_zero_skip_unit/test_index
add wave -noupdate -radix decimal sim:/tb_zero_skip_unit/input_data
add wave -noupdate -radix hex     sim:/tb_zero_skip_unit/input_data
add wave -noupdate -radix decimal sim:/tb_zero_skip_unit/weight
add wave -noupdate -divider {Zero-skip extractor}
add wave -noupdate -radix binary  sim:/tb_zero_skip_unit/load
add wave -noupdate -radix binary  sim:/tb_zero_skip_unit/consume
add wave -noupdate -radix hex     sim:/tb_zero_skip_unit/remaining_bits
add wave -noupdate -radix binary  sim:/tb_zero_skip_unit/valid
add wave -noupdate -radix unsigned sim:/tb_zero_skip_unit/shift_amount
add wave -noupdate -radix binary  sim:/tb_zero_skip_unit/last_one
add wave -noupdate -radix decimal sim:/tb_zero_skip_unit/cycle_count
add wave -noupdate -divider {Accumulator}
add wave -noupdate -radix decimal sim:/tb_zero_skip_unit/expected_partial
add wave -noupdate -radix decimal sim:/tb_zero_skip_unit/accumulator
add wave -noupdate -radix decimal sim:/tb_zero_skip_unit/accumulator_next
add wave -noupdate -radix decimal sim:/tb_zero_skip_unit/expected_accumulator
TreeUpdate [SetDefaultTree]
configure wave -namecolwidth 260
configure wave -valuecolwidth 120
configure wave -timelineunits ns
update
