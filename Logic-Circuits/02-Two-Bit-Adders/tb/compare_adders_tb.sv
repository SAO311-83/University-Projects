`timescale 1ns/1ns

module mycomparetestbench();

    logic a1, a0, b1, b0, c0;

    wire c21, s11, s01, c22, s12, s02, c23, s13, s03;

     Mycompare test (
        .a1(a1), .a0(a0), .b1(b1), .b0(b0), .c0(c0),
        .c21(c21), .s11(s11), .s01(s01), .c22(c22), .s12(s12), .s02(s02), .c23(c23), .s13(s13), .s03(s03)
    );
        initial begin
        for (int i  = 0; i < 32; i++) begin
            for (int j = 0; j < 32; j++) begin

                {a1, a0, b1, b0, c0} = i;
        #300;
        {a1, a0, b1, b0, c0} = j;
        #300;

            end
        end

        $finish;
    end

endmodule
