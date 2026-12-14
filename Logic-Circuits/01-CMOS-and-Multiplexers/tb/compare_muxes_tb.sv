`timescale 1ns/1ns

module BothMux4to1TB();
    wire OP1, OP2;
    logic Ia = 0, Ib = 0, Ic =0, Id = 0, Is0 = 0, Is1 = 0;
    Mycom test(.a(Ia), .b(Ib), .c(Ic), .d(Id), .s0(Is0), .s1(Is1), .w1(OP1), .w2(OP2));
        initial begin
            #100 Ia = 1;
            #100 Is1 = 1; Ib = 1;
            #100 Is1 = 0; Is0 = 1; Ic = 1;
            #100 Is1 = 1; Id = 1;
            #100 Is0 = 0; Is1 = 0; Ia = 0; Ib = 0; Ic = 0; Id = 0;
            #100 Ia = 0;
            #100 Is1 = 1; Ib = 0;
            #100 Is1 = 0; Is0 = 1; Ic = 0;
            #100 Is1 = 1; Id = 0;
            Ia = 0; Ib = 0; Ic = 0; Id = 0; Is0 = 0; Is1 = 0;
        #100 $stop; end
endmodule
