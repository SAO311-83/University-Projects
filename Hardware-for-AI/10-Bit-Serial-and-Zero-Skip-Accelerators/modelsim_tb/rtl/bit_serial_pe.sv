`timescale 1ns/1ps

// Reference interface for the signed bit-serial PE used by the testbenches.
// To test your project RTL, replace this file in the compile script with your
// own bit_serial_pe.v, keeping/adapting the five ports below in the TB.
module bit_serial_pe #(
    parameter integer WEIGHT_WIDTH = 8,
    parameter integer ACC_WIDTH    = 32
) (
    input  logic signed [WEIGHT_WIDTH-1:0] weight,
    input  logic                            serial_bit,
    input  logic                            sign_bit,
    input  logic [$clog2(WEIGHT_WIDTH)-1:0] shift_amount,
    input  logic signed [ACC_WIDTH-1:0]     accumulator,
    output logic signed [ACC_WIDTH-1:0]     accumulator_next
);
    logic signed [ACC_WIDTH-1:0] weight_extended;
    logic signed [ACC_WIDTH-1:0] shifted_weight;
    logic signed [ACC_WIDTH-1:0] partial_product;

    always_comb begin
        weight_extended = {{(ACC_WIDTH-WEIGHT_WIDTH){weight[WEIGHT_WIDTH-1]}}, weight};
        shifted_weight  = weight_extended <<< shift_amount;

        if (!serial_bit)
            partial_product = '0;
        else if (sign_bit)
            partial_product = -shifted_weight;
        else
            partial_product = shifted_weight;

        accumulator_next = accumulator + partial_product;
    end
endmodule
