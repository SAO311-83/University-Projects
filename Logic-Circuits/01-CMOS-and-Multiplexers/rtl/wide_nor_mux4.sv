`timescale 1ns/1ns

module MyMux4to1v3(input a, b, c, d, s0, s1, output w);
    wire a_o, b_o, c_o, d_o, s0_not, s1_not;
    nor #(10, 7) s0_n(s0_not, s0, s0), s1_n(s1_not, s1, s1);
    nor #(15, 21) a_noro(a_o,s1, a, s0), b_noro(b_o,s1_not, b, s0), c_noro(c_o,s1, c, s0_not), d_noro(d_o,s1_not, d, s0_not);
    nor #(20, 28) F_nor(w, a_o,b_o,c_o,d_o);
endmodule
