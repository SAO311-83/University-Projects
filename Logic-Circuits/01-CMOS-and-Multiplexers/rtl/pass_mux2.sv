`timescale 1ns/1ns

module Mynot (input a, output w);
    supply1 Vdd;
    supply0 Gnd;
    pmos #(5,6,7) T1(w, Vdd, a);
    nmos #(3,4,5) T2(w, Gnd, a);
endmodule

module MyMux (input a,s,b , output w);
    wire s_n;
    Mynot test(s, s_n);
    nmos #(3,4,5) T1(w, a, s_n);
    nmos #(3,4,5) T2(w, b, s);
endmodule
