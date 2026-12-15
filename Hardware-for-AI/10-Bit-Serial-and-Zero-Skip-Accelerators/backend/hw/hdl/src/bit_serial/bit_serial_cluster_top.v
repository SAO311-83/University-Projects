`include "hw_config.vh"

module bit_serial_cluster_top #(
    parameter integer MAX_INPUT_SIZE = `MAX_INPUT_SIZE,
    parameter integer INPUT_D_W = `INPUT_D_W,
    parameter integer MAX_PES = `MAX_PES,
    parameter integer PE_D_W = `PE_D_W,
    parameter integer INPUT_WEIGHT_ADDR_WIDTH = $clog2(MAX_INPUT_SIZE),
    parameter integer WEIGHT_DATA_WIDTH = `WEIGHT_MEM_D_W,
    parameter integer BYTE_REG_NUM = MAX_PES * (PE_D_W / 8)
) (
    input  wire clk,
    input  wire rstn,
    input  wire [$clog2(MAX_INPUT_SIZE)-1:0] input_num,
    input  wire [$clog2(MAX_PES)-1:0] output_num,
    input  wire relu,
    input  wire [`INPUT_ZP_WIDTH-1:0] input_zp,
    input  wire start,
    output wire done,
    output wire logic_wen,
    output wire input_weight_ren,
    output wire [INPUT_WEIGHT_ADDR_WIDTH-1:0] input_weight_address,
    input  wire [MAX_PES*WEIGHT_DATA_WIDTH-1:0] weight_data,
    input  wire [INPUT_D_W-1:0] input_data,
    output wire ra_ld_axi,
    output wire ra_ld_acc,
    output wire axi_ram_ld,
    output wire [BYTE_REG_NUM*8-1:0] ra_in_acc,
    input  wire [BYTE_REG_NUM*8-1:0] register_array
);

wire input_counter_clr;
wire input_counter_ld;
wire input_counter_co;
wire serializer_load;
wire serializer_step;
wire serializer_last_bit;
wire serializer_prefetch_bit;
wire input_is_last;

bit_serial_cluster_dp #(
    .MAX_INPUT_SIZE(MAX_INPUT_SIZE),
    .INPUT_WEIGHT_ADDR_WIDTH(INPUT_WEIGHT_ADDR_WIDTH),
    .MAX_PES(MAX_PES),
    .INPUT_D_W(INPUT_D_W),
    .BYTE_REG_NUM(BYTE_REG_NUM)
) MDP (
    .clk(clk),
    .rstn(rstn),
    .input_size(input_num),
    .input_data(input_data),
    .weight_data(weight_data),
    .input_zp(input_zp),
    .input_counter_clr(input_counter_clr),
    .input_counter_ld(input_counter_ld),
    .input_counter_co(input_counter_co),
    .input_weight_address(input_weight_address),
    .serializer_load(serializer_load),
    .serializer_step(serializer_step),
    .serializer_last_bit(serializer_last_bit),
    .serializer_prefetch_bit(serializer_prefetch_bit),
    .input_is_last(input_is_last),
    .register_array(register_array),
    .ra_in_acc(ra_in_acc)
);

bit_serial_cluster_ctrl MCTRL (
    .clk(clk),
    .rstn(rstn),
    .start(start),
    .serializer_last_bit(serializer_last_bit),
    .serializer_prefetch_bit(serializer_prefetch_bit),
    .input_is_last(input_is_last),
    .logic_wen(logic_wen),
    .done(done),
    .ra_ld_axi(ra_ld_axi),
    .ra_ld_acc(ra_ld_acc),
    .axi_ram_ld(axi_ram_ld),
    .input_weight_ren(input_weight_ren),
    .input_counter_clr(input_counter_clr),
    .input_counter_ld(input_counter_ld),
    .serializer_load(serializer_load),
    .serializer_step(serializer_step)
);

endmodule
