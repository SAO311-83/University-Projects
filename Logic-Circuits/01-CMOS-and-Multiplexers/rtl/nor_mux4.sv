`timescale 1ns/1ns

module MyMux4to1v2(input a, b, c, d, s0, s1, output w);
    wire a_1, a_o, b_1, b_o, c_1, c_o, d_1,d_o, s0_not, s1_not, a_1_n, b_1_n, c_1_n, d_1_n, w_n;
    nor #(10, 14) s0_n(s0_not, s0, s0), s1_n(s1_not, s1, s1);
    nor #(10, 14) a_nor1(a_1, s0, a), b_nor1(b_1 ,s0, b), c_nor1(c_1 ,s0_not, c), d_nor1(d_1,s0_not, d);
    nor #(10, 14) a1_not(a_1_n, a_1, a_1), b1_not(b_1_n, b_1, b_1), c1_not(c_1_n, c_1, c_1), d1_not(d_1_n, d_1, d_1);
    nor #(10, 14) a_noro(a_o,s1, a_1_n), b_noro(b_o,s1_not, b_1_n), c_noro(c_o,s1, c_1_n), d_noro(d_o,s1_not, d_1_n);
    nor #(20, 28) F_nor(w, a_o,b_o,c_o,d_o);
endmodule
