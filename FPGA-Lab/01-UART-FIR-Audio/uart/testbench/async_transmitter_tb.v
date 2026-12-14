`timescale 1ns/1ps

module async_transmitter_tb;

    reg clk;
    reg TxD_start;
    reg [7:0] TxD_data;
    wire TxD;
    wire TxD_busy;

    async_transmitter #(
        .ClkFrequency(50000000),
        .Baud(115200),
        .Oversampling(1)
    ) dut (
        .clk(clk),
        .TxD_start(TxD_start),
        .TxD_data(TxD_data),
        .TxD(TxD),
        .TxD_busy(TxD_busy)
    );

    always #500 clk = ~clk;

    initial begin
        clk = 0;
        TxD_start = 0;
        TxD_data = 8'b00000000;

        #2000;

        TxD_data = 8'b10100101; // 0xA5
        TxD_start = 1;
        #1000;
        TxD_start = 0;

        // Wait for the transmission to finish.
        wait (TxD_busy == 1);
        wait (TxD_busy == 0);

        // Leave a short gap between frames.
        #5000;

        // Send the second byte.
        TxD_data = 8'b00111100; // 0x3C
        TxD_start = 1;
        #1000;
        TxD_start = 0;

        wait (TxD_busy == 1);
        wait (TxD_busy == 0);

        #10000;
        $stop;
    end

    // Print the signal values.
    initial begin
        $monitor("time=%0t | TxD_start=%b | TxD_busy=%b | TxD=%b | TxD_data=%b",
                  $time, TxD_start, TxD_busy, TxD, TxD_data);
    end

endmodule
