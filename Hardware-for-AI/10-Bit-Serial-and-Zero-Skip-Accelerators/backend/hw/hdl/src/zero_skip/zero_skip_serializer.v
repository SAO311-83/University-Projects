module zero_skip_serializer #(
    parameter integer INPUT_WIDTH = 8
) (
    input  wire                          clk,
    input  wire                          rstn,
    input  wire                          load,
    input  wire                          consume,
    input  wire signed [INPUT_WIDTH-1:0] parallel_input,
    output wire                          valid,
    output wire [$clog2(INPUT_WIDTH)-1:0] shift_amount,
    output wire                          sign_bit,
    output wire                          last_one
);

reg [INPUT_WIDTH-1:0] remaining_bits_r;

always @(posedge clk) begin
    if (!rstn)
        remaining_bits_r <= 0;
    else if (load)
        remaining_bits_r <= parallel_input;
    else if (consume && valid)
        remaining_bits_r[shift_amount] <= 1'b0;
end

priority_encoder_lsb #(
    .WIDTH(INPUT_WIDTH)
) ENCODER (
    .bits(remaining_bits_r),
    .valid(valid),
    .index(shift_amount)
);

assign sign_bit = shift_amount == INPUT_WIDTH - 1;
assign last_one =
    valid && ((remaining_bits_r & (remaining_bits_r - 1'b1)) == 0);

endmodule
