module LAB1_top(CLOCK_50, SW, UART_RXD, UART_TXD, LEDR);

input CLOCK_50;
input [8:0] SW;
output [15:0] LEDR;

input UART_RXD;
output UART_TXD;

parameter ClkFrequency = 50000000;
parameter Baud = 115200;
parameter Oversampling = 4;



top DUT (
    .clk(CLOCK_50),
    .rst(SW[0]),
    .UART_IN(UART_RXD),
    .UART_OUT(UART_TXD)
);


endmodule
