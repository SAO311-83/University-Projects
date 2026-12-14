`timescale 1ns/1ns
module TB();

    localparam WIDTH = 16;
    localparam LENGTH = 64;
    localparam NUMBER_OF_INPUTS = 221184;
    reg clk = 1'b0;
    reg rst = 1'b0;
    wire inter_RxD;
    wire inter_TxD;
    reg [7:0] data_in = 8'd0;
    reg trans_start = 1'b0;
    wire [7:0] data_out;
    wire data_ready;
    wire busy;

    async_transmitter trans1
    (
    .clk(clk),
    .TxD_start(trans_start),
    .TxD_data(data_in),
    .TxD(inter_RxD),
    .TxD_busy(busy)
    );


    top DUT
    (
    .clk(clk),
    .rst(rst),
    .UART_IN(inter_RxD),
    .UART_OUT(inter_TxD)
    );

Reciever rec1 (
    .clk(clk),
    .rst(rst),
    .RxD(inter_TxD),
    .Ready(data_ready),
    .RecievedData(data_out)
);





    always #5 clk = ~clk;
    initial
        begin
            #3 rst = 1'b1;
            #20 rst = 1'b0;
            #10 data_in = 8'b00100101;
            #10 trans_start = 1'b1;
            wait(inter_RxD == 1'b0);
            wait(busy == 1'b0);
            #10 data_in = 8'b00000001;
            #10 trans_start = 1'b1;
            wait(inter_RxD == 1'b0);
            trans_start = 1'b0;
            wait(busy == 1'b0);
            #10000000 ;
            #10 data_in = 8'b00001110;
            #10 trans_start = 1'b1;
            wait(inter_RxD == 1'b0);
            wait(busy == 1'b0);
            #10 data_in = 8'b00010001;
            #10 trans_start = 1'b1;
            wait(inter_RxD == 1'b0);
            trans_start = 1'b0;
            wait(busy == 1'b0);
            #10000000 $stop;


        end



endmodule
