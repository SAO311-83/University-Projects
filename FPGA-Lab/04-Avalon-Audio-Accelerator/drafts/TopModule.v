module ACC_TOP (
    input start,
    input [31 : 0] data_in,
    input [31 : 0] addr_in,
    output reg [31 : 0] addr_out,
    output reg [31 : 0] buff_out,
    output done;
)

wire ld_en_size_count, ld_en_num_count, ld_size_reg, ld_num_reg, ld_addr_reg;
wire cnt_num, cnt_size;
wire init_tmp, ld_tmp;
wire sel_addr, buf_wr_en;
wire [18 : 0] size,
wire [10 : 0] num,

ACC_DP  dpppp(
    .CSI_CLOCK_CLK(CSI_CLOCK_CLK),
    .CSI_CLOCK_RESET_N(CSI_CLOCK_RESET_N),
    .ld_en_size_count(ld_en_size_count),
    .ld_en_num_count(ld_en_num_count),
    .ld_size_reg(ld_size_reg),
    .ld_num_reg(ld_num_reg),
    .ld_addr_reg(ld_addr_reg),
    .cnt_num(cnt_num),
    .cnt_size(cnt_size),
    .init_tmp(init_tmp),
    .ld_tmp(ld_tmp),
    .sel_addr(sel_addr),
    .buf_wr_en(buf_wr_en),
    .size(size),
    .num(num),
    .addr_in(addr_in),
    .data(data),
    .buff_out(buff_out),
    .addr_out(addr_out),
    .num_co(num_co) ,
    .size_co(size_co)
);

ACC_CU_MAIN cuuuuuuu(
    .CSI_CLOCK_CLK(CSI_CLOCK_CLK),
    .CSI_CLOCK_RESET_N(CSI_CLOCK_RESET_N),
    .start(start)
    .num_co(num_co),
    .size_co(size_co),
    .wait_request(wait_request),
    .done(done),
    .ld_en_size_count(ld_en_size_count),
    .ld_en_num_count(ld_en_num_count),
    .ld_size_reg(ld_size_reg),
    .ld_num_reg(ld_num_reg),
    .ld_addr_reg(ld_addr_reg),
    .cnt_num(cnt_num),
    .cnt_size(cnt_size),
    .init_tmp(init_tmp),
    .ld_tmp(ld_tmp),
    .sel_addr(sel_addr),
    .buf_wr_en(buf_wr_en),
    .read_request(read_request)
);

endmodule
module ACC_DP (
    input ld_en_size_count, ld_en_num_count, ld_size_reg, ld_num_reg, ld_addr_reg,
    input cnt_num, cnt_size,
    input init_tmp, ld_tmp,
    input sel_addr, buf_wr_en,
    input [18 : 0] size,
    input [10 : 0] num,
    input [31 : 0] addr_in,
    input [31 : 0] data,
    output reg [31 : 0] buff_out,
    output reg [31 : 0] addr_out,
    output wire num_co , size_co
);

endmodule
module ACC_CU_MAIN (
    input wire CSI_CLOCK_CLK,
    input wire CSI_CLOCK_RESET_N,
    input start,
    input num_co, size_co,
    input wait_request,
    output reg done,
    output reg ld_en_size_count, ld_en_num_count, ld_size_reg, ld_num_reg, ld_addr_reg,
    output reg cnt_num, cnt_size,
    output reg init_tmp, ld_tmp,
    output reg sel_addr, buf_wr_en,
    output reg read_request
);
endmodule
