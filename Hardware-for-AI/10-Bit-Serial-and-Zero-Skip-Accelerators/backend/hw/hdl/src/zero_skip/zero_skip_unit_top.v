module zero_skip_unit_top #(
    parameter integer INPUT_WIDTH = 8,
    parameter integer WEIGHT_WIDTH = 8,
    parameter integer ACC_WIDTH = 32
) (
    input  wire clk,
    input  wire rstn,
    input  wire clear,
    input  wire load,
    input  wire consume,
    input  wire signed [INPUT_WIDTH-1:0] input_value,
    input  wire signed [WEIGHT_WIDTH-1:0] weight,
    input  wire signed [ACC_WIDTH-1:0] bias,
    output wire valid,
    output wire [$clog2(INPUT_WIDTH)-1:0] shift_amount,
    output wire sign_bit,
    output wire last_one,
    output reg  signed [ACC_WIDTH-1:0] accumulator
);

wire signed [ACC_WIDTH-1:0] accumulator_next;

zero_skip_serializer #(
    .INPUT_WIDTH(INPUT_WIDTH)
) SERIALIZER (
    .clk(clk),
    .rstn(rstn),
    .load(load),
    .consume(consume),
    .parallel_input(input_value),
    .valid(valid),
    .shift_amount(shift_amount),
    .sign_bit(sign_bit),
    .last_one(last_one)
);

bit_serial_pe #(
    .INPUT_WIDTH(INPUT_WIDTH),
    .WEIGHT_WIDTH(WEIGHT_WIDTH),
    .ACC_WIDTH(ACC_WIDTH)
) PE (
    .accumulator(accumulator),
    .weight(weight),
    .serial_bit(1'b1),
    .shift_amount(shift_amount),
    .sign_bit(sign_bit),
    .accumulator_next(accumulator_next)
);

always @(posedge clk) begin
    if (!rstn)
        accumulator <= 0;
    else if (clear)
        accumulator <= bias;
    else if (consume && valid)
        accumulator <= accumulator_next;
end

endmodule
