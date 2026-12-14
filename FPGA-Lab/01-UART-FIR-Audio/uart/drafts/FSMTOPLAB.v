module  FSMTOPLAB(
    input  wire clk,
    input  wire rst,
    input  wire in_ready,
    input  wire out_valid,
    input  wire  busy,

    output reg ld0, ld1, ld2, ld3,
    output reg in_valid,
    output reg selt,
    output reg start
);

    localparam [3:0]
        S_IDLE = 4'd0,
        S_WAIT0 = 4'd1,
        S_LOAD_LSB = 4'd2,
        S_WAIT1 = 4'd3,
        S_LOAD_MSB = 4'd4,
        S_FIR_START = 4'd5,
        S_FIR_WAIT = 4'd6,
        S_LOAD_OUT = 4'd7,
        S_SEND_LSB = 4'd8,
        S_WAIT2 = 4'd9,
        S_SEND_MSB = 4'd10,
        S_WAIT3 = 4'd11

    reg [3:0] state, next_state;

    always @(posedge clk or rst) begin
        if (rst_n)
            state <= S_IDLE;
        else
            state <= next_state;
    end


    always @* begin
        ld0 = 0;
        ld1 = 0;
        ld2 = 0;
        ld3 = 0;
        in_valid = 0;
        selt = 0;
        start = 0;
        case (state)
            S_LOAD_LSB: begin ld0 = 1; end

            S_LOAD_MSB: begin ld1 = 1; end

            S_FIR_START: begin in_valid = 1; end

            S_LOAD_OUT: begin ld2 = 1; ld3 = 1; end

            S_SEND_LSB: begin selt = 0; start = 1; end

            S_SEND_MSB: begin selt = 1; start = 1; end

            default: begin
                ld0 = 0;
                ld1 = 0;
                ld2 = 0;
                ld3 = 0;
                in_valid = 0;
                selt = 0;
                start = 0;
            end
        endcase
    end


    always @* begin
        next_state = state;

        case (state)
            S_IDLE: begin next_state = in_ready ? S_IDLE : S_WAIT0; end

            S_WAIT0: begin next_state = in_ready ? S_LOAD_LSB : S_WAIT0; end

            S_LOAD_LSB: begin next_state = in_ready ? S_LOAD_LSB : S_WAIT1; end

            S_WAIT1: begin next_state = in_ready ? S_LOAD_MSB : S_WAIT2; end

            S_LOAD_MSB: begin next_state = in_ready ? S_LOAD_MSB : S_FIR_START; end

            S_FIR_START: begin next_state = S_FIR_WAI; end

            S_FIR_WAIT: begin next_state = out_valid ? S_LOAD_OUT : S_FIR_WAIT; end

            S_LOAD_OUT: begin next_state = S_SEND_LSB; end

            S_SEND_LSB: begin next_state = busy ? S_WAIT2 : S_SEND_LSB; end

            S_WAIT2: begin next_state = busy ? S_WAIT2 : S_SEND_MSB; end

            S_SEND_MSB: begin next_state = busy ? S_WAIT3 : S_SEND_MSB; end

            S_WAIT3: begin next_state = busy ? S_WAIT3 : S_IDLE; end

            default: begin next_state = S_IDLE; end
        endcase
    end

endmodule
