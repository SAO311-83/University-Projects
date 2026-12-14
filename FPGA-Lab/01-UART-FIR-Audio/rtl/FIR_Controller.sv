module FIR_Controller (clk, rst, inputValid, outputValid, address, flush, shift, freeze);

    parameter FIR_size = 64;
    localparam address_size = $clog2(FIR_size);

    input clk, rst, inputValid;
    output logic outputValid, flush, shift, freeze;
    output [address_size-1:0] address;

    logic [2:0] ps, ns;

    logic [address_size:0] countCycles = 0;
    logic [address_size-1:0] countAddr = 0;

    assign address = countAddr;

    parameter [2:0] IDLE = 0, INIT = 1, WAIT = 2, EXE = 3, OUTPUT_VALID = 4;

    always @(ps, inputValid, countCycles) begin: FSM1
        ns = IDLE;
        case(ps)
            IDLE: ns = inputValid ? INIT : IDLE;

            INIT: ns = WAIT;

            WAIT: ns = EXE;

            EXE: begin
                if(countCycles == FIR_size)
                    ns = OUTPUT_VALID;
                else
                    ns = EXE;
            end

            OUTPUT_VALID: ns = IDLE;
        endcase
    end

    always @(ps) begin: FSM2
        flush = 1'b0; outputValid = 1'b0; shift = 1'b0; freeze = 1'b0;
        case(ps)
            //IDLE: doesnt have any signals

            INIT: begin
                shift = 1'b1;
                flush = 1'b1;
            end

            //EXE: the counter is inside the FSM (line 59) so no signals are needed

            OUTPUT_VALID: begin
                outputValid = 1'b1;
                freeze = 1'b1;
            end
        endcase
    end

    always @(posedge clk) begin: counting
        countCycles <= (ns == EXE) ? (countCycles + 1) : 0;
        countAddr <= (ns == EXE) ? (countAddr + 1) : 0;
    end


    always @(posedge clk, posedge rst) begin: next_state
        if(rst)
            ps <= IDLE;
        else
            ps <= ns;
    end

endmodule
