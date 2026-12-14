`timescale 1ns/1ps

module uart_receiver_tb;

    reg clk;
    reg rst;
    reg rx;
    wire data_ready;
    wire [7:0] data_out;

    // Instantiate the receiver
    UART_Receiver #(
        .CLK_FREQ(50_000_000),
        .BAUD(115200),
        .OVERSAMPLE(4)
    ) dut (
        .clk(clk),
        .rst(rst),
        .rx(rx),
        .data_ready(data_ready),
        .data_out(data_out)
    );

    // Clock generation (50 MHz → period = 20ns)
    always #10 clk = ~clk;

    // === UART timing ===
    // Bit period for 115200 baud ≈ 8.68 µs
    localparam BIT_PERIOD = 8680; // in ns

    // === Task to send one byte serially ===
    task send_byte;
        input [7:0] data;
        integer i;
        begin
            // Start bit
            rx = 1'b0;
            #(BIT_PERIOD);

            // Data bits (LSB first)
            for (i = 0; i < 8; i = i + 1) begin
                rx = data[i];
                #(BIT_PERIOD);
            end

            // Stop bit
            rx = 1'b1;
            #(BIT_PERIOD);

            // Wait between frames
            #(BIT_PERIOD * 2);
        end
    endtask

    // === Main stimulus ===
    initial begin
        clk = 0;
        rst = 1;
        rx  = 1; // idle line = 1
        #(BIT_PERIOD * 5);
        rst = 0;

        // Send first byte (0xA5)
        send_byte(8'hA5);

        // Send second byte (0x3C)
        send_byte(8'h3C);

        // Finish simulation
        #(BIT_PERIOD * 10);
        $stop;
    end

    // === Monitor signals ===
    initial begin
        $monitor("time=%0t | rx=%b | ready=%b | data_out=%b (%h)",
                 $time, rx, data_ready, data_out, data_out);
    end

endmodule
