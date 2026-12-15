module input_serializer #(
    parameter integer INPUT_WIDTH = 8
) (
    input  wire                         clk,
    input  wire                         rstn,
    input  wire                         load,
    input  wire                         step,
    input  wire signed [INPUT_WIDTH-1:0] parallel_input,
    output wire                         serial_bit,
    output wire [$clog2(INPUT_WIDTH)-1:0] shift_amount,
    output wire                         sign_bit,
    output wire                         last_bit
);

reg signed [INPUT_WIDTH-1:0] input_r;
reg [$clog2(INPUT_WIDTH)-1:0] bit_index_r;

always @(posedge clk) begin
    if (!rstn) begin
        input_r <= 0;
        bit_index_r <= 0;
    end
    else if (load) begin
        input_r <= parallel_input;
        bit_index_r <= 0;
    end
    else if (step) begin
        if (bit_index_r != INPUT_WIDTH - 1)
            bit_index_r <= bit_index_r + 1'b1;
    end
end

assign serial_bit = input_r[bit_index_r];
assign shift_amount = bit_index_r;
assign sign_bit = bit_index_r == INPUT_WIDTH - 1;
assign last_bit = sign_bit;

endmodule
