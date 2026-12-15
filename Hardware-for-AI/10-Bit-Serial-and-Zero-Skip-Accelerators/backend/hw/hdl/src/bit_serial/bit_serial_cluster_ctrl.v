module bit_serial_cluster_ctrl (
    input  wire clk,
    input  wire rstn,
    input  wire start,
    input  wire serializer_last_bit,
    input  wire serializer_prefetch_bit,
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
    output reg  serializer_step
);

localparam [2:0]
    S_IDLE = 3'd0,
    S_LOAD_BIAS = 3'd1,
    S_LOAD_INPUT = 3'd2,
    S_SERIAL = 3'd3,
    S_WRITE_TO_MEM = 3'd4,
    S_WAIT_ACK = 3'd5;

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
            next_state = S_SERIAL;
        S_SERIAL:
            next_state = (serializer_last_bit && input_is_last)
                         ? S_WRITE_TO_MEM : S_SERIAL;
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
        serializer_step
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
        S_SERIAL: begin
            ra_ld_acc = 1'b1;
            serializer_step = 1'b1;

            // Synchronous BRAM is read one cycle early. Current weights are
            // retained in a latch while the next operand is prefetched.
            if (serializer_prefetch_bit && !input_is_last) begin
                input_weight_ren = 1'b1;
                input_counter_ld = 1'b1;
            end
            if (serializer_last_bit && !input_is_last)
                serializer_load = 1'b1;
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
