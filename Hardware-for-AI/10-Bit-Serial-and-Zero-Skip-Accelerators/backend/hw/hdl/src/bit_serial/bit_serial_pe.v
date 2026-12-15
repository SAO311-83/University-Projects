module bit_serial_pe #(
    parameter integer INPUT_WIDTH = 8,
    parameter integer WEIGHT_WIDTH = 8,
    parameter integer ACC_WIDTH = 32
) (
    input  wire signed [ACC_WIDTH-1:0]    accumulator,
    input  wire signed [WEIGHT_WIDTH-1:0] weight,
    input  wire                           serial_bit,
    input  wire [$clog2(INPUT_WIDTH)-1:0] shift_amount,
    input  wire                           sign_bit,
    output wire signed [ACC_WIDTH-1:0]    accumulator_next
);

wire signed [ACC_WIDTH-1:0] weight_extended;
wire signed [ACC_WIDTH-1:0] shifted_weight;
wire signed [ACC_WIDTH-1:0] partial_product;

assign weight_extended = {
    {(ACC_WIDTH-WEIGHT_WIDTH){weight[WEIGHT_WIDTH-1]}}, weight
};
assign shifted_weight = weight_extended <<< shift_amount;
assign partial_product = !serial_bit ? 0 :
                         sign_bit ? -shifted_weight : shifted_weight;
assign accumulator_next = accumulator + partial_product;

endmodule
