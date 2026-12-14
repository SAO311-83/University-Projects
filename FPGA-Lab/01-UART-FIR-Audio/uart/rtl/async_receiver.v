module UART_Receiver #(
    parameter CLK_FREQ = 50000000,
    parameter BAUD = 115200,
    parameter OVERSAMPLE = 4
)(
    input wire clk,
    input wire rst,
    input wire rx,
    output reg data_ready,
    output reg [7:0] data_out
);

    wire baud_tick;
    BaudTickGen #(
        .ClkFrequency(CLK_FREQ),
        .Baud(BAUD),
        .Oversampling(OVERSAMPLE)
    ) baud_gen (
        .clk(clk),
        .enable(1'b1),
        .tick(baud_tick)
    );

    reg [1:0] sample_cnt;
    reg sample_en;
    wire sample_mid, sample_done;

    always @(posedge baud_tick or posedge rst) begin
        if (rst)
            sample_cnt <= 2'd0;
        else if (sample_en)
            sample_cnt <= sample_cnt + 1'b1;
    end

    assign sample_mid  = (sample_cnt == 2'b01) & sample_en;
    assign sample_done = &{sample_cnt, sample_en};

    reg shift_en;
    always @(posedge baud_tick or posedge rst) begin
        if (rst)
            data_out <= 8'd0;
        else if (shift_en)
            data_out <= {rx, data_out[7:1]};
    end

    // FSM State definitions
    localparam S_IDLE = 4'd0,
               S_BIT0 = 4'd1, S_BIT1 = 4'd2, S_BIT2 = 4'd3,
               S_BIT3 = 4'd4, S_BIT4 = 4'd5, S_BIT5 = 4'd6,
               S_BIT6 = 4'd7, S_BIT7 = 4'd8, S_STOP = 4'd9;

    reg [3:0] state, next_state;

    // Next state logic
    always @(*) begin
        next_state = state;
        case (state)
            S_IDLE: if (!rx) next_state = S_BIT0;
            S_BIT0: if (sample_done) next_state = S_BIT1;
            S_BIT1: if (sample_done) next_state = S_BIT2;
            S_BIT2: if (sample_done) next_state = S_BIT3;
            S_BIT3: if (sample_done) next_state = S_BIT4;
            S_BIT4: if (sample_done) next_state = S_BIT5;
            S_BIT5: if (sample_done) next_state = S_BIT6;
            S_BIT6: if (sample_done) next_state = S_BIT7;
            S_BIT7: if (sample_done) next_state = S_STOP;
            S_STOP: if (sample_done) next_state = S_IDLE;
            default: next_state = S_IDLE;
        endcase
    end

    // Output logic
    always @(*) begin
        sample_en  = 1'b0;
        shift_en   = 1'b0;
        data_ready = 1'b0;

        case (state)
            S_IDLE: data_ready = 1'b1;
            S_BIT0, S_BIT1, S_BIT2, S_BIT3,
            S_BIT4, S_BIT5, S_BIT6, S_BIT7, S_STOP: begin
                sample_en = 1'b1;
                shift_en  = sample_mid;
            end
        endcase
    end

    // State update
    always @(posedge baud_tick or posedge rst) begin
        if (rst)
            state <= S_IDLE;
        else
            state <= next_state;
    end

endmodule
