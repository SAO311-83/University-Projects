module zero_skip_cluster_ctrl (
    input  wire clk,
    input  wire rstn,
    input  wire start,
    input  wire serializer_valid,
    input  wire serializer_last_one,
    input  wire input_is_last,
    output reg  logic_wen,
    output reg  done,
    output reg  ra_ld_axi,
    output reg  ra_ld_acc,
    output reg  axi_ram_ld,
    output reg  input_weight_ren,
    output reg  input_counter_clr,
    output reg  input_counter_ld,
    output reg  serializer_load,
    output reg  serializer_consume
);

localparam [2:0]
    S_IDLE = 3'd0,
    S_LOAD_BIAS = 3'd1,
    S_LOAD_INPUT = 3'd2,
    S_PROCESS = 3'd3,
    S_ADVANCE = 3'd4,
    S_WRITE_TO_MEM = 3'd5,
    S_WAIT_ACK = 3'd6;

reg [2:0] present_state;
reg [2:0] next_state;

always @(posedge clk) begin
    if (!rstn)
        present_state <= S_IDLE;
    else
        present_state <= next_state;
end

always @(*) begin
    next_state = present_state;
    case (present_state)
        S_IDLE:
            next_state = start ? S_LOAD_BIAS : S_IDLE;
        S_LOAD_BIAS:
            next_state = S_LOAD_INPUT;
        S_LOAD_INPUT:
            next_state = S_PROCESS;
        S_PROCESS:
            next_state = (!serializer_valid || serializer_last_one)
                         ? S_ADVANCE : S_PROCESS;
        S_ADVANCE:
            next_state = input_is_last ? S_WRITE_TO_MEM : S_LOAD_INPUT;
        S_WRITE_TO_MEM:
            next_state = S_WAIT_ACK;
        S_WAIT_ACK:
            next_state = start ? S_WAIT_ACK : S_IDLE;
        default:
            next_state = S_IDLE;
    endcase
end

always @(*) begin
    {
        done,
        logic_wen,
        ra_ld_axi,
        ra_ld_acc,
        axi_ram_ld,
        input_weight_ren,
        input_counter_clr,
        input_counter_ld,
        serializer_load,
        serializer_consume
    } = 0;

    case (present_state)
        S_IDLE:
            input_counter_clr = 1'b1;
        S_LOAD_BIAS: begin
            ra_ld_axi = 1'b1;
            input_weight_ren = 1'b1;
        end
        S_LOAD_INPUT:
            serializer_load = 1'b1;
        S_PROCESS: begin
            if (serializer_valid) begin
                ra_ld_acc = 1'b1;
                serializer_consume = 1'b1;
            end
        end
        S_ADVANCE: begin
            if (!input_is_last) begin
                input_weight_ren = 1'b1;
                input_counter_ld = 1'b1;
            end
        end
        S_WRITE_TO_MEM: begin
            axi_ram_ld = 1'b1;
            logic_wen = 1'b1;
            done = 1'b1;
        end
        S_WAIT_ACK: begin
            logic_wen = !start;
            done = start;
        end
    endcase
end

endmodule
