module priority_encoder_lsb #(
    parameter integer WIDTH = 8
) (
    input  wire [WIDTH-1:0] bits,
    output reg              valid,
    output reg [$clog2(WIDTH)-1:0] index
);

integer bit_position;
always @(*) begin
    valid = 1'b0;
    index = 0;
    for (bit_position = WIDTH - 1; bit_position >= 0; bit_position = bit_position - 1) begin
        if (bits[bit_position]) begin
            valid = 1'b1;
            index = bit_position[$clog2(WIDTH)-1:0];
        end
    end
end

endmodule
