`timescale 1ns/1ns

module Adder01(input a, b, output w, c);
    wire an, bn, y;
    not #(5,7) a_not(an, a), b_not(bn, b);
    nor #(10, 14) n1(y, a, b), n2(c, an, bn), n3(w, y, c);
endmodule

module Adder(input a0, a1, b0, b1, c0, output s0, s1, c2);
    wire w0, w1, w2, ca1, ca2, ca3, ca4, NI;
    Adder01 add1(a0, b0, w0, ca1), add2(c0, w0, s0, ca2), add3(ca1, ca2, w1, NI);
    Adder01 add4(a1, b1, w2, ca4), add5(w1, w2, s1, ca3), add6(ca3, ca4, c2, NI);
endmodule
