`timescale 1ns/1ns

module MUX(input a, b, s, output w);
    assign #12 w = s ? b : a;
endmodule
module Adder02(input a, b, output w, c);
    wire a_not;
    not#(5,7) n1(a_not, a);
    MUX m1(a, a_not, b, w), m2(b, a, b, c);
endmodule
module M_Adder(input a0, a1, b0, b1, c0, output s0, s1, c2);
    wire w0, w1, w2, ca1, ca2, ca3, ca4;
    Adder02 add1(a0, b0, w0, ca1), add2(c0, w0, s0, ca2);
    MUX m1(ca1, ca2, ca2, w1);
    Adder02 add4(a1, b1, w2, ca4), add5(w1, w2, s1, ca3);
    MUX m2(ca3, ca4, ca4, c2);
endmodule
