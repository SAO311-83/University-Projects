module top(
    input clk,
    input rst,
    input UART_IN,
    output UART_OUT
);

    wire [7:0] RXD_out, TXD_in;
    wire [7:0] l1,l2,m1,m2;
    wire [37:0] FIR_output;

    wire inready, invalid, outvalid, start, busy;
    wire ld0,ld1,ld2,ld3;
    wire selT;

    Reciever  async_rx (
        .clk(clk),
        .rst(rst),
        .RxD(UART_IN),
        .RecievedData(RXD_out),
        .Ready(inready)
    );

    reg8 RXD_reg_LSB (
        .clk(clk),
        .reset(rst),
        .load_en(ld0),
        .data_in(RXD_out),
        .data_out(l1)
    );
    reg8 RXD_reg_MSB (
        .clk(clk),
        .reset(rst),
        .load_en(ld1),
        .data_in(RXD_out),
        .data_out(m1)
    );

    reg8 TXD_reg_LSB (
        .clk(clk),
        .reset(rst),
        .load_en(ld2),
        .data_in(FIR_output[23:16]),
        .data_out(l2)
    );

    reg8 TXD_reg_MSB (
        .clk(clk),
        .reset(rst),
        .load_en(ld3),
        .data_in(FIR_output[32:24]),
        .data_out(m2)
    );

    FIR_top FIR_inst (
        .clk(clk),
        .rst(rst),
        .FIR_input({l1,m1}),
        .FIR_output(FIR_output),
        .inputValid(invalid),
        .outputValid(outvalid)
    );

    mux muxuut(
        .Data_In0(l2),
        .Data_In1(m2),
        .Select(selT),
        .Mux_Out(TXD_in)
    );

    async_transmitter async_tx (
        .clk(clk),
        .TxD_start(start),
        .TxD_data(TXD_in),
        .TxD(UART_OUT),
        .TxD_busy(busy)
    );

    FSMTOPLAB fsm_inst (
        .clk(clk),
        .rst(rst),
        .in_ready(inready),
        .out_valid(outvalid),
        .busy(busy),
        .ld0(ld0),
        .ld1(ld1),
        .ld2(ld2),
        .ld3(ld3),
        .in_valid(invalid),
        .selt(selT),
        .start(start)
    );

endmodule
