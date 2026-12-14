`timescale 1ns/1ns

module Mynot (input a, output w);
    supply1 Vdd;
    supply0 Gnd;
    pmos #(5,6,7) T1(w, Vdd, a);
    nmos #(3,4,5) T2(w, Gnd, a);
endmodule

module MyMux (input a,b,s , output w);
    wire s_n;
    Mynot test(s, s_n);
    nmos #(3,4,5) T1(w, a, s_n);
    nmos #(3,4,5) T2(w, b, s);
endmodule

module MyMux4to1p2(input a,b,c,d,s0,s1, output w);
    wire aorc, bord;
    MyMux m1(a, c, s0, aorc), m2(b, d, s0, bord);
    MyMux m3(aorc, bord, s1, w);
endmodule
