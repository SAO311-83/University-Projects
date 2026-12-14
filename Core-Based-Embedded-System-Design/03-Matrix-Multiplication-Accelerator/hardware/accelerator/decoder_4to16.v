module decoder_4to16 ( en, datain, dataout );

    input en;
    input [3:0] datain;
    output reg [15:0] dataout;

	always @(en, datain) begin
        if (!en) begin
            dataout = 16'b0000000000000000;
        end else begin
            case (datain)
                4'b0000:   dataout = 16'b0000000000000001;
                4'b0001:   dataout = 16'b0000000000000010;
                4'b0010:   dataout = 16'b0000000000000100;
                4'b0011:   dataout = 16'b0000000000001000;
                4'b0100:   dataout = 16'b0000000000010000;
                4'b0101:   dataout = 16'b0000000000100000;
                4'b0110:   dataout = 16'b0000000001000000;
                4'b0111:   dataout = 16'b0000000010000000;
                4'b1000:   dataout = 16'b0000000100000000;
                4'b1001:   dataout = 16'b0000001000000000;
                4'b1010:   dataout = 16'b0000010000000000;
                4'b1011:   dataout = 16'b0000100000000000;
                4'b1100:   dataout = 16'b0001000000000000;
                4'b1101:   dataout = 16'b0010000000000000;
                4'b1110:   dataout = 16'b0100000000000000;
                4'b1111:   dataout = 16'b1000000000000000;
                default: dataout = 16'b0000000000000000;
            endcase
        end
	end
endmodule
