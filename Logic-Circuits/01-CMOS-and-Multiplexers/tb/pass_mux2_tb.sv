`timescale 1ns/1ns

module MyMuxTB();
    wire OP;
    logic Ia = 0, Ib = 0, Is =0;
    MyMux test( .w(OP), .a(Ia), .b(Ib), .s(Is));
        initial begin
            #100 Is = 1; Ib = 1;
            #100 Is = 0; Ia = 1; Ib = 0;
            #100 Is = 1;
            #100 Ib = 1;
            #100 Ib = 0;
            #100 Is = 1; Ib = 1;
            #100 Ia = 1; Ib = 0;
            #100 Is = 0; Ia = 0;
            #100 Is = 1; Ib = 1;
            #100 Ib = 0;
            #100 Ia = 1; Ib = 1;
            #100 Is = 0; Ia = 0; Ib =0;
        #100 $stop; end
endmodule
