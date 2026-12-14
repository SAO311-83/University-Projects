// **************************************************************************************
// Filename: gpio_mat.sv
// Project:
// Version: 1.0 (corrected for address map 0x1000-0x1020)
// Date:
//
// Description:
//
// Dependencies:
//
// File content description:
// a gpio: 0->ctl 1->sts 4->out,8->in (others are reserved)
//		[7F0] ctl: {6'b0 (reserved), interrupt_enable, port_in enable}
//		[7F1] sts: {6'b0 (reserved), error, interrupt}
//		[7F2] rsv
//		[7F3] rsv
//		[4] out
//		[5] rsv
//		[6] rsv
//		[7] rsv
//		[8]  in
//		[9]  rsv
//		[10] rsv
//		[11] rsv
//		[12] rsv
//		[13] rsv
//		[14] rsv
//		[15] rsv
// **************************************************************************************

module gpio_mat
#(
    parameter ADDRESSWIDTH = 13,        // changed from 11 to 13 (full offset)
    parameter ADDRESSWIDTH_BUF = 8,     // buffer address width for 1KB (2^8 * 4 = 1024 bytes)
    parameter INPUT_SIZE = 9
)
(
    input  logic clk,
    input  logic rst,
    input  logic cs,
    input  logic rd,
    input  logic wr,
    input  logic [3:0] data_be_i,
    input  logic [ADDRESSWIDTH-1:0] address,
    input  logic [31:0] datain,
    output logic [31:0] dataout,
    output logic data_valid_o,
    input  logic data_req_i,
    output logic data_gnt_o,
    output logic irq_o,
    input  logic irq_ack_i,

    input  logic [31:0] port_in,
    input  logic pclk_i,
    input  logic psync_i,
    output logic [31:0] port_out,
    output logic pclk_o,
    output logic psync_o
);

    logic [7:0] reg_cfg_ctl;
    logic [7:0] reg_cfg_sts;
    logic [31:0] dataout_cfg;

    logic interrupt;
    logic err;

    logic cs_buf;
    logic cs_cfg;
    logic cs_buf_reg;
    logic cs_cfg_reg;
    logic irq_ack_i_reg;

    logic [ADDRESSWIDTH_BUF-1:0] address_ibuf;  // use parameter width
    logic [31:0] dataout_ibuf;
    logic push_ibuf;
    logic pop_obuf;
    logic psync_reg;

    assign pclk_o = pclk_i;
    assign psync_o = psync_i;

    assign cs_buf = (cs == 1'b1) && (
                       (address[10] == 1'b0) ||                         // original 0x000-0x3FF
                       (address[12] == 1'b1 && address[11:4] == 8'b0)   // new 0x1000-0x1020
                    );
    assign cs_cfg = (cs == 1'b1 && address[10:2] == 9'b111111100) ? 1'b1 : 1'b0;

    logic [ADDRESSWIDTH_BUF-1:0] buf_addr;
    assign buf_addr = (address[12] == 1'b1 && address[11:4] == 8'b0) ?
                      {2'b0, address[3:2]} :                    // high region -> 0..8
                      address[ADDRESSWIDTH_BUF+2-1:2];          // low region original

    // Input buffer write counter (address_ibuf is used as write address for port_in)
    counter #(
        .WIDTH(ADDRESSWIDTH_BUF)
    ) inbuf_cnt (
        .clk    (pclk_i),
        .rst    (rst),
        .en     (push_ibuf),
        .clr    (psync_i),
        .cnt_o  (address_ibuf)
    );

    assign push_ibuf = (address_ibuf < INPUT_SIZE) ? 1'b1 : 1'b0;

    always @(posedge clk, rst) begin
        if (rst)
            psync_reg <= 1'b0;
        else if (interrupt)
            psync_reg <= 1'b0;
        else if (psync_i)
            psync_reg <= 1'b1;
    end
    assign interrupt = (address_ibuf == INPUT_SIZE && psync_reg == 1'b1) ? 1'b1 : 1'b0;

    buffer_2port #(
        .ADDRESSWIDTH(ADDRESSWIDTH_BUF)
    ) input_buffer (
        .clk(clk),
        .rst (rst),
        .cs (1'b1),
        .rd_i (rd & data_req_i),
        .rd_address_i (buf_addr),
        .rd_data_o (dataout_ibuf),
        .wr_i (push_ibuf),
        .wr_address_i (address_ibuf),
        .wr_data_i (port_in)
    );

    assign pop_obuf = push_ibuf;

    buffer_2port #(
        .ADDRESSWIDTH(ADDRESSWIDTH_BUF)
    ) output_buffer (
        .clk (clk),
        .rst(rst),
        .cs(1'b1),
        .rd_i (pop_obuf),
        .rd_address_i   (address_ibuf),
        .rd_data_o (port_out),
        .wr_i(cs_buf & wr & data_req_i),
        .wr_address_i (buf_addr),
        .wr_data_i (datain)
    );

    // WR_CFG
    always @(posedge clk, rst) begin   // reg_cfg_ctl
        if (rst == 1'b1)
            reg_cfg_ctl <= {8{1'b1}};   // enabling all ports
        else if (cs_cfg == 1'b1 && wr == 1'b1 && data_be_i[0] == 1'b1)
            reg_cfg_ctl <= datain[7:0];
    end

    always @(posedge clk, rst) begin   // reg_cfg_sts
        if (rst == 1'b1)
            reg_cfg_sts <= {8{1'b0}};
        else if (cs_cfg == 1'b1 && wr == 1'b1 && data_be_i[1] == 1'b1)
            reg_cfg_sts <= ~datain[15:8] & reg_cfg_sts;
        else begin
            if (interrupt)
                reg_cfg_sts[0] <= 1'b1;
            if (err)
                reg_cfg_sts[1] <= 1'b1;
        end
    end

    always @(posedge clk or rst) begin
        if (rst)
            dataout_cfg <= 32'b0;
        else begin
            if (cs_cfg == 1'b1 && rd == 1'b1)
                dataout_cfg <= {16'b0, reg_cfg_sts, reg_cfg_ctl};
            else
                dataout_cfg <= 32'b0;
        end
    end

    always @(posedge clk) begin
        cs_buf_reg <= cs_buf;
    end
    always @(posedge clk) begin
        cs_cfg_reg <= cs_cfg;
    end

    assign dataout = (cs_buf_reg == 1'b1) ? dataout_ibuf :
                     (cs_cfg_reg == 1'b1) ? dataout_cfg : 32'b0;

    always @(posedge clk) begin
        irq_ack_i_reg <= irq_ack_i;
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            irq_o <= 1'b0;
        end else begin
            if (reg_cfg_ctl[1] == 1'b1 && interrupt == 1'b1) begin
                irq_o <= 1'b1;
            end else if (irq_ack_i == 1'b1) begin
                irq_o <= 1'b0;
            end
        end
    end

    assign err = (cs_buf == 1'b1 && wr == 1'b1 && data_be_i != 4'b1111) ? 1'b1 : 1'b0;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            data_valid_o <= 1'b0;
        end else begin
            if (data_req_i) begin
                data_valid_o <= 1'b1;
            end else begin
                data_valid_o <= 1'b0;
            end
        end
    end

    always @(rst or data_req_i) begin
        data_gnt_o <= 1'b0;
        if (rst) begin
            data_gnt_o <= 1'b0;
        end else begin
            data_gnt_o <= data_req_i;
        end
    end

endmodule
