module gpio #(
    parameter DATAWIDTH = 8
)
(
    input clk,
    input rst,
    input cs,
    input rd,
    input wr,
    input [3:0] address,
    input [DATAWIDTH-1:0] datain,
    output reg [DATAWIDTH-1:0] dataout,
    output ready,

    input [DATAWIDTH-1:0] port_in_0,
    input [DATAWIDTH-1:0] port_in_1,
    input [DATAWIDTH-1:0] port_in_2,
    input [DATAWIDTH-1:0] port_in_3,
    input [DATAWIDTH-1:0] port_in_4,
    input [DATAWIDTH-1:0] port_in_5,
    input [DATAWIDTH-1:0] port_in_6,
    input [DATAWIDTH-1:0] port_in_7,

    output [DATAWIDTH-1:0] port_out_0,
    output [DATAWIDTH-1:0] port_out_1,
    output [DATAWIDTH-1:0] port_out_2,
    output [DATAWIDTH-1:0] port_out_3
);

    reg [DATAWIDTH-1:0] ctl;
    reg [DATAWIDTH-1:0] sts;

    reg [DATAWIDTH-1:0] out_0, out_1, out_2, out_3;

    reg [DATAWIDTH-1:0] in_0_old, in_1_old, in_2_old, in_3_old;
    reg [DATAWIDTH-1:0] in_4_old, in_5_old, in_6_old, in_7_old;

    assign ready = 1'b1;

    assign port_out_0 = out_0;
    assign port_out_1 = out_1;
    assign port_out_2 = out_2;
    assign port_out_3 = out_3;

    wire chg0 = ctl[0] && (port_in_0 != in_0_old);
    wire chg1 = ctl[1] && (port_in_1 != in_1_old);
    wire chg2 = ctl[2] && (port_in_2 != in_2_old);
    wire chg3 = ctl[3] && (port_in_3 != in_3_old);
    wire chg4 = ctl[4] && (port_in_4 != in_4_old);
    wire chg5 = ctl[5] && (port_in_5 != in_5_old);
    wire chg6 = ctl[6] && (port_in_6 != in_6_old);
    wire chg7 = ctl[7] && (port_in_7 != in_7_old);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            ctl <= 8'b0;
            sts <= 8'b0;

            out_0 <= 8'b0;
            out_1 <= 8'b0;
            out_2 <= 8'b0;
            out_3 <= 8'b0;

            in_0_old <= 8'b0;
            in_1_old <= 8'b0;
            in_2_old <= 8'b0;
            in_3_old <= 8'b0;
            in_4_old <= 8'b0;
            in_5_old <= 8'b0;
            in_6_old <= 8'b0;
            in_7_old <= 8'b0;
        end else begin

            if (chg0 || chg4) sts[0] <= 1'b1;
            if (chg1 || chg5) sts[1] <= 1'b1;
            if (chg2 || chg6) sts[2] <= 1'b1;
            if (chg3 || chg7) sts[3] <= 1'b1;

            if (sts[0] || sts[1] || sts[2] || sts[3])
                sts[4] <= 1'b1;

            if (cs && wr) begin
                case (address)
                    4'h0: ctl <= datain;

                    4'h1: begin
                        sts <= sts & ~datain;
                    end

                    4'h4: out_0 <= datain;
                    4'h5: out_1 <= datain;
                    4'h6: out_2 <= datain;
                    4'h7: out_3 <= datain;

                    4'h8, 4'h9, 4'hA, 4'hB,
                    4'hC, 4'hD, 4'hE, 4'hF: begin
                        sts[5] <= 1'b1;
                    end

                    default: begin
                    end
                endcase
            end

            if(ctl[0]) in_0_old <= port_in_0;
            if(ctl[1]) in_1_old <= port_in_1;
            if(ctl[2]) in_2_old <= port_in_2;
            if(ctl[3]) in_3_old <= port_in_3;
            if(ctl[4]) in_4_old <= port_in_4;
            if(ctl[5]) in_5_old <= port_in_5;
            if(ctl[6]) in_6_old <= port_in_6;
            if(ctl[7]) in_7_old <= port_in_7;
        end
    end

    always @(*) begin
        dataout = 8'b0;

        if (cs && rd) begin
            case (address)
                4'h0: dataout = ctl;
                4'h1: dataout = sts;
                4'h2: dataout = 8'b0;
                4'h3: dataout = 8'b0;

                4'h4: dataout = out_0;
                4'h5: dataout = out_1;
                4'h6: dataout = out_2;
                4'h7: dataout = out_3;

                4'h8: dataout = ctl[0] ? port_in_0 : 8'b0;
                4'h9: dataout = ctl[1] ? port_in_1 : 8'b0;
                4'hA: dataout = ctl[2] ? port_in_2 : 8'b0;
                4'hB: dataout = ctl[3] ? port_in_3 : 8'b0;
                4'hC: dataout = ctl[4] ? port_in_4 : 8'b0;
                4'hD: dataout = ctl[5] ? port_in_5 : 8'b0;
                4'hE: dataout = ctl[6] ? port_in_6 : 8'b0;
                4'hF: dataout = ctl[7] ? port_in_7 : 8'b0;

                default: dataout = 8'b0;
            endcase
        end
    end

endmodule
