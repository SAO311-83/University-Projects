module ACC_DP (
    input wire CSI_CLOCK_CLK,
    input wire CSI_CLOCK_RESET_N,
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

reg [10 : 0] num_count, num_in;
reg [18 : 0] size_count, size_in;
reg [31 : 0] addr_in_reg;

reg [18:0] size_;
reg [10:0] num_;
reg [31:0] addr_;
reg [31:0] temp_;
wire [31:0] temp , buf_in;

assign size_co = (size_count == size - 1 ) && cnt_num;
assign num_co = (num_count == num - 1 ) && cnt_size;

//counters
always @(posedge CSI_CLOCK_CLK) begin
    if (CSI_CLOCK_RESET_N) begin
        num_count <= 0;
        size_count <= 0;
    end else begin
        if (ld_en_num_count) begin
            num_count <= num_;
        end

        else if (cnt_num) begin
            if (num_count == num_ - 1)
                num_count <= 11'd1;
            else
                num_count <= num_count + 1;
        end

        if (ld_en_size_count) begin
            size_count <= size_;
        end

        else if (cnt_size) begin
            if (size_count == size_ - 1)
                size_count <= 19'd1;
            else
                size_count <= size_count + 1;
        end
    end

end

//registers
always @ (posedge CSI_CLOCK_CLK)begin
    if(CSI_CLOCK_RESET_N) begin
        size_ <= 0;
        addr_ <= 0;
        temp_ <= 0;
        buff_out <= 0;
        num_ <= 0;
    end else begin
        if (ld_size_reg)
        size_ <= size;

    if (ld_num_reg)
        num_ <= num;

    if (ld_addr_reg)begin
        if (sel_addr)
            addr_ <= addr_in;
        else
            addr_ <= addr_ +1;
    end

    if (init_tmp)
        temp_ <= 32'd0;

    else if (ld_tmp)
        temp_ <= temp;

    if (buf_wr_en)
        buff_out <= buf_in;
    end
end


assign temp = data + temp_;
assign buf_in = temp_ / size_;

endmodule
