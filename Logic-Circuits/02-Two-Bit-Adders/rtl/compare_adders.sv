`timescale 1ns/1ns

module Mycompare(input a0, a1, b0, b1, c0, output s01, s11, c21, s02, s12, c22, s03, s13, c23);
    Adder p1(.a1(a1), .a0(a0), .b1(b1), .b0(b0), .c0(c0), .c2(c21), .s1(s11), .s0(s01));
    A_Adder p2(.a1(a1), .a0(a0), .b1(b1), .b0(b0), .c0(c0), .c2(c22), .s1(s12), .s0(s02));
    M_Adder p3(.a1(a1), .a0(a0), .b1(b1), .b0(b0), .c0(c0), .c2(c23), .s1(s13), .s0(s03));
endmodule
