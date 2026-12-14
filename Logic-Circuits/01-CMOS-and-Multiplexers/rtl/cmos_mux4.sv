`timescale 1ns/1ns

module MyNor (input a,b, output w);
    wire y;
    supply1 Vdd;
    supply0 Gnd;
    pmos #(5,6,7) T1(y,Vdd,b);
    pmos #(5,6,7) T2(w,y,a);
    nmos #(3,4,5) T3(w,Gnd,b);
    nmos #(3,4,5) T4(w,Gnd,a);
endmodule

module MyNor4to1 (input a,b,c,d, output w);
    wire y1,y2,y3;
    supply1 Vdd;
    supply0 Gnd;
    pmos #(5,6,7) T1(y1,Vdd,a);
    pmos #(5,6,7) T2(y2,y1,b);
    pmos #(5,6,7) T3(y3,y2,c);
    pmos #(5,6,7) T4(w,y3,d);
    nmos #(3,4,5) T5(w,Gnd,a);
    nmos #(3,4,5) T6(w,Gnd,b);
    nmos #(3,4,5) T7(w,Gnd,c);
    nmos #(3,4,5) T8(w,Gnd,d);
endmodule

module Mynot (input a, output w);
    supply1 Vdd;
    supply0 Gnd;
    pmos #(5,6,7) T1(w, Vdd, a);
    nmos #(3,4,5) T2(w, Gnd, a);
endmodule

module MyMux4to1(input a,b,c,d,s0,s1, output w);
    wire a_1, a_o, b_1, b_o, c_1, c_o, d_1,d_o, s0_not, s1_not, a_1_n, b_1_n, c_1_n, d_1_n;
    Mynot S0_NOT(s0, s0_not), S1_NOT(s1, s1_not);
    MyNor a_nor1(a,s0, a_1), b_nor1(b,s0, b_1), c_nor1(c,s0_not, c_1), d_nor1(d,s0_not, d_1);
    Mynot a1_not(a_1, a_1_n), b1_not(b_1, b_1_n), c1_not(c_1, c_1_n), d1_not(d_1, d_1_n);
    MyNor a_noro(a_1_n,s1, a_o), b_noro(b_1_n,s1_not, b_o), c_noro(c_1_n,s1, c_o), d_noro(d_1_n,s1_not, d_o);
    MyNor4to1 F_nor(a_o,b_o,c_o,d_o, w);

endmodule
