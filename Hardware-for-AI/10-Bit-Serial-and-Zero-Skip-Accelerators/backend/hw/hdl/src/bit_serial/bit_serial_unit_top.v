module bit_serial_unit_top #(
    parameter integer INPUT_WIDTH = 8,
    parameter integer WEIGHT_WIDTH = 8,
    parameter integer ACC_WIDTH = 32
) (
    input  wire clk,
    input  wire rstn,
    input  wire clear,
    input  wire load,
    input  wire step,
    input  wire signed [INPUT_WIDTH-1:0] input_value,
    input  wire signed [WEIGHT_WIDTH-1:0] weight,
    input  wire signed [ACC_WIDTH-1:0] bias,
    output wire serial_bit,
    output wire [$clog2(INPUT_WIDTH)-1:0] shift_amount,
    output wire sign_bit,
    output reg  signed [ACC_WIDTH-1:0] accumulator
);

wire last_bit;
wire signed [ACC_WIDTH-1:0] accumulator_next;

input_serializer #(
    .INPUT_WIDTH(INPUT_WIDTH)
) SERIALIZER (
    .clk(clk),
    .rstn(rstn),
    .load(load),
    .step(step),
    .parallel_input(input_value),
    .serial_bit(serial_bit),
    .shift_amount(shift_amount),
    .sign_bit(sign_bit),
    .last_bit(last_bit)
);

bit_serial_pe #(
    .INPUT_WIDTH(INPUT_WIDTH),
    .WEIGHT_WIDTH(WEIGHT_WIDTH),
    .ACC_WIDTH(ACC_WIDTH)
) PE (
    .accumulator(accumulator),
    .weight(weight),
    .serial_bit(serial_bit),
    .shift_amount(shift_amount),
    .sign_bit(sign_bit),
    .accumulator_next(accumulator_next)
);

always @(posedge clk) begin
    if (!rstn)
        accumulator <= 0;
    else if (clear)
        accumulator <= bias;
    else if (step)
        accumulator <= accumulator_next;
end

endmodule
