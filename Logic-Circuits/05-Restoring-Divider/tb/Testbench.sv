`timescale 1ns/1ns

module RestoringDivider_Testbench;
    logic clk;
    logic reset;
    logic start;
    logic [7:0] dividend;
    logic [7:0] divisor;
    logic [7:0] quotient;
    logic [7:0] remainder;
    logic ready;

    // Instantiate the top module
    RestoringDivider_Top uut (
        .clk(clk),
        .reset(reset),
        .start(start),
        .dividend(dividend),
        .divisor(divisor),
        .quotient(quotient),
        .remainder(remainder),
        .ready(ready)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Test procedure
    initial begin
        // Initialize signals
        start = 0;
        dividend = 8'd0;
        divisor = 8'd0;

        // Release reset
        #10 reset = 0;

        // Test case 1: Dividend > Divisor
        #10;
        dividend = 8'd100;
        divisor = 8'd3;
        start = 1;
        #10 start = 0;
        wait (ready);
        #10;

        // Test case 2: Dividend < Divisor
        #10;
        dividend = 8'd5;
        divisor = 8'd10;
        start = 1;
        #10 start = 0;
        wait (ready);
        #10;

        // Test case 3: Dividend = Divisor
        #10;
        dividend = 8'd50;
        divisor = 8'd50;
        start = 1;
        #10 start = 0;
        wait (ready);
        #10;

        // Test case 4: Dividend is zero
        #10;
        dividend = 8'd0;
        divisor = 8'd7;
        start = 1;
        #10 start = 0;
        wait (ready);
        #10;

        // Test case 5: Dividend is a multiple of Divisor
        #10;
        dividend = 8'd64;
        divisor = 8'd8;
        start = 1;
        #10 start = 0;
        wait (ready);
        #10;

        // Test case 6: Large Dividend and Divisor
        #10;
        dividend = 8'd255;
        divisor = 8'd5;
        start = 1;
        #10 start = 0;
        wait (ready);
        #10;

        // Test case 7: Small Dividend and Divisor
        #10;
        dividend = 8'd2;
        divisor = 8'd1;
        start = 1;
        #10 start = 0;
        wait (ready);
        #10;

        // Test case 8: Nonzero remainder
        #10;
        dividend = 8'd67;
        divisor = 8'd5;
        start = 1;
        #10 start = 0;
        wait (ready);
        #10;

        // Test case 9: Final operand pair
        #10;
        dividend = 8'd39;
        divisor = 8'd9;
        start = 1;
        #10 start = 0;
        wait (ready);
        #10;
        $stop;
    end
endmodule
