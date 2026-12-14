`timescale 1ns/1ns

module RestoringDivider_Datapath(
    input logic clk,
    input logic reset,
    input logic start,
    input logic shift,
    input logic done,
    input logic [7:0] dividend,
    input logic [7:0] divisor,
    output logic [7:0] quotient,
    output logic [7:0] remainder,
    output logic ready
);
    logic [7:0] A, Q, M;

    always @(posedge clk, posedge reset) begin
        if (reset) begin
            A <= 8'd0;
            Q <= 8'd0;
            M <= 8'd0;
            ready <= 0;
        end else if (start) begin
            A <= 8'd0;
            Q <= dividend;
            M <= divisor;
            ready <= 0;
        end else if (shift) begin
            {A, Q} = ({A, Q} << 1);
            A = A - M;
            Q[0] = (A[7] == 0);
            A = (A[7] == 1) ? (A + M) : A;
        end else if (done) begin
            quotient <= Q;
            remainder <= A;
            ready <= 1;
        end

    end
endmodule
