`timescale 1ns/1ns

module Mycom(input a, b, c, d, s0, s1, output w1, w2);
    MyMux4to1v3 test1(a, b, c, d, s0, s1, w1);
    MyMux4to1p2 test2(a, b, c, d, s0, s1, w2);
endmodule
