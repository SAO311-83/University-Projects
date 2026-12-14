`timescale 1ns/1ns
module Adder3Bit(input  a2,a1,a0,b2,b1,b0,output c3,c2,c1,c0);
wire w1 , w2 , w3 , w4 , w5 , w6;
xor #(5) x1( c0 , a0 , b0);
xor #(5) x2( w1 , a1 , b1);
xor #(5) x3( c1 , w1 , w2);
xor #(5) x4( w3 , a2 , b2);
xor #(5) x5( c2 , w3 , w4);

and #(3) and1( w2 , a0 , b0);
and #(3) and2( w4 , a1 , b1);
and #(3) and3( w5 , w3 , w4);
and #(3) and4( w6 , a2 , b2);

or #(4) o1(c3 , w5 , w6);
endmodule
