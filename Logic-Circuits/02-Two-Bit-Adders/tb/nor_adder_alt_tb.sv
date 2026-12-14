`timescale 1ns/1ns

module testbench();

    // Inputs
    logic a1, a0, b1, b0, c0;

    // Outputs
    wire c2, s1, s0;

    // Instantiate the design under test (DUT)
    Adder dut (
        .a1(a1), .a0(a0), .b1(b1), .b0(b0), .c0(c0),
        .c2(c2), .s1(s1), .s0(s0)
    );

    // Stimulus
    initial begin
        // Iterate through all possible input combinations
        for (int i = 0; i < 32; i++) begin
            for (int j = 0; j < 32; j++) begin
                // Assign input values
                {a1, a0, b1, b0, c0} = i;
        #300;
        {a1, a0, b1, b0, c0} = j;
        #300;
                // Delay for a short duration

                // Display inputs
                //$display("Inputs: a1 = %b, a0 = %b, b1 = %b, b0 = %b, c0 = %b", a1, a0, b1, b0, c0);

                // Display outputs
                //#300 $display("Outputs: c2 = %b, s1 = %b, s0 = %b", c2, s1, s0);
            end
        end

        // End simulation
        $finish;
    end

endmodule
