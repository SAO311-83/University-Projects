`timescale 1ns/1ps

// LSB-first zero-skip serializer / priority encoder.
module zero_skip_serializer #(
    parameter integer INPUT_WIDTH = 8
) (
    input  logic                          clk,
    input  logic                          rst_n,
    input  logic                          load,
    input  logic                          consume,
    input  logic [INPUT_WIDTH-1:0]        parallel_input,
    output logic [INPUT_WIDTH-1:0]        remaining_bits,
    output logic                          valid,
    output logic [$clog2(INPUT_WIDTH)-1:0] shift_amount,
    output logic                          last_one
);
    integer i;
    logic found;
    logic [INPUT_WIDTH-1:0] minus_one;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            remaining_bits <= '0;
        else if (load)
            remaining_bits <= parallel_input;
        else if (consume && valid)
            remaining_bits[shift_amount] <= 1'b0;
    end

    always_comb begin
        valid        = |remaining_bits;
        shift_amount = '0;
        found        = 1'b0;

        // LSB-priority encoder: the first set bit has the smallest index.
        for (i = 0; i < INPUT_WIDTH; i = i + 1) begin
            if (!found && remaining_bits[i]) begin
                shift_amount = i[$clog2(INPUT_WIDTH)-1:0];
                found = 1'b1;
            end
        end

        minus_one = remaining_bits - {{(INPUT_WIDTH-1){1'b0}}, 1'b1};
        last_one  = valid && ((remaining_bits & minus_one) == '0);
    end
endmodule
