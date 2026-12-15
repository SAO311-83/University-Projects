`include "hw_config.vh"

module bit_serial_cluster_dp #(
    parameter integer PE_D_W = `PE_D_W,
    parameter integer MAX_INPUT_SIZE = `MAX_INPUT_SIZE,
    parameter integer INPUT_WEIGHT_ADDR_WIDTH = $clog2(MAX_INPUT_SIZE),
    parameter integer MAX_PES = `MAX_PES,
    parameter integer INPUT_D_W = `INPUT_D_W,
    parameter integer WEIGHT_MEM_D_W = `WEIGHT_MEM_D_W,
    parameter integer BYTE_REG_NUM = MAX_PES * (PE_D_W / 8)
) (
    input  wire clk,
    input  wire rstn,
    input  wire [$clog2(MAX_INPUT_SIZE)-1:0] input_size,
    input  wire [INPUT_D_W-1:0] input_data,
    input  wire [WEIGHT_MEM_D_W*MAX_PES-1:0] weight_data,
    input  wire [`INPUT_ZP_WIDTH-1:0] input_zp,
    input  wire input_counter_clr,
    input  wire input_counter_ld,
    output wire input_counter_co,
    output wire [INPUT_WEIGHT_ADDR_WIDTH-1:0] input_weight_address,
    input  wire serializer_load,
    input  wire serializer_step,
    output wire serializer_last_bit,
    output wire serializer_prefetch_bit,
    output reg  input_is_last,
    input  wire [BYTE_REG_NUM*8-1:0] register_array,
    output wire [BYTE_REG_NUM*8-1:0] ra_in_acc
);

reg [INPUT_WEIGHT_ADDR_WIDTH-1:0] input_counter_r;
reg [WEIGHT_MEM_D_W*MAX_PES-1:0] weight_latch_r;
wire signed [INPUT_D_W:0] centered_input_wide;
wire signed [INPUT_D_W-1:0] centered_input;
wire serial_bit;
wire [$clog2(INPUT_D_W)-1:0] shift_amount;
wire sign_bit;

always @(posedge clk) begin
    if (!rstn || input_counter_clr)
        input_counter_r <= 0;
    else if (input_counter_ld)
        input_counter_r <= input_counter_r + 1'b1;

    if (!rstn) begin
        weight_latch_r <= 0;
        input_is_last <= 1'b0;
    end
    else if (serializer_load) begin
        weight_latch_r <= weight_data;
        input_is_last <= input_counter_r >= input_size;
    end
end

assign input_counter_co = input_counter_r >= input_size;
assign input_weight_address = input_counter_r + input_counter_ld;
assign centered_input_wide =
    $signed({1'b0, input_data}) - $signed({1'b0, input_zp});
assign centered_input = centered_input_wide[INPUT_D_W-1:0];

input_serializer #(
    .INPUT_WIDTH(INPUT_D_W)
) SERIALIZER (
    .clk(clk),
    .rstn(rstn),
    .load(serializer_load),
    .step(serializer_step),
    .parallel_input(centered_input),
    .serial_bit(serial_bit),
    .shift_amount(shift_amount),
    .sign_bit(sign_bit),
    .last_bit(serializer_last_bit)
);

assign serializer_prefetch_bit =
    shift_amount == INPUT_D_W - 2;

genvar pe;
generate
    for (pe = 0; pe < MAX_PES; pe = pe + 1) begin : PE_ARRAY
        bit_serial_pe #(
            .INPUT_WIDTH(INPUT_D_W),
            .WEIGHT_WIDTH(WEIGHT_MEM_D_W),
            .ACC_WIDTH(PE_D_W)
        ) PE (
            .accumulator(
                $signed(register_array[pe*PE_D_W +: PE_D_W])
            ),
            .weight(
                $signed(weight_latch_r[pe*WEIGHT_MEM_D_W +: WEIGHT_MEM_D_W])
            ),
            .serial_bit(serial_bit),
            .shift_amount(shift_amount),
            .sign_bit(sign_bit),
            .accumulator_next(
                ra_in_acc[pe*PE_D_W +: PE_D_W]
            )
        );
    end
endgenerate

endmodule
