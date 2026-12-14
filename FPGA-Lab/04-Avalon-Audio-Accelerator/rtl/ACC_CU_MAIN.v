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

    parameter [2:0] IDLE = 0, INIT = 1, NUM_CHECK = 2, MEM_ACC = 3, ACCU = 4, LD_BUF = 5, DONE = 6;
    reg [2:0] ps , ns;

    always @(posedge CSI_CLOCK_CLK) begin
        if (CSI_CLOCK_RESET_N == 0)
            ps <= IDLE;
        else
            ps <= ns;
    end

    always @(ps, start, num_co, size_co, wait_request) begin
        case (ps)
            IDLE: ns = (start == 1) ? INIT : IDLE;
            INIT: ns = NUM_CHECK;
            NUM_CHECK: ns = (num_co == 1) ? DONE : MEM_ACC;
            MEM_ACC: ns = (wait_request == 1) ? MEM_ACC : ACCU;
            ACCU: ns = (size_co == 1) ? LD_BUF : MEM_ACC;
            LD_BUF: ns = NUM_CHECK;
            DONE: ns = IDLE;
            default:
        endcase
    end

    always @(ps) begin
        done = 0;
        ld_en_size_count = 0;
        ld_en_num_count = 0;
        ld_size_reg = 0;
        ld_num_reg = 0;
        ld_addr_reg = 0;
        cnt_num = 0;
        cnt_size = 0;
        init_tmp = 0;
        ld_tmp = 0;
        sel_addr = 0;
        buf_wr_en = 0;
        read_request = 0;
        case (ps)
            IDLE: ;
            INIT: begin
                ld_en_num_count = 1;
                ld_en_size_count = 1;
                sel_addr = 1;
                ld_addr_reg = 1;
                ld_size_reg = 1;
                ld_num_reg = 1;
            end
            NUM_CHECK: init_tmp = 1;
            MEM_ACC: read_request = 1;
            ACCU: begin
                ld_tmp = 1;
                cnt_size = 1;
                sel_addr = 0;
                ld_addr_reg = 1;
            end
            LD_BUF: begin
                buf_wr_en = 1;
                cnt_num = 1;
            end
            DONE: done = 1;
            default: ;
        endcase
    end

endmodule
