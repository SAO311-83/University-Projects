`timescale 1ns/1ns
module MyNorTB();
    wire OP;
    logic I1 = 0, I2 = 0;

    MyNor Test(.a(I1), .b(I2), .w(OP));
        initial begin
            #100 I2 = 1;
            #100 I1 = 1;
            #100 I1 = 0;
            #100 I2 = 0;
        #100
        $stop;
         end
endmodule
