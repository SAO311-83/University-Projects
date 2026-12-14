module memory ( clk, rst, en, wr, rd, adr, datain, dataout );
	parameter ADR_WIDTH = 8;
	parameter SIZE = 1 << ADR_WIDTH; // 256
	parameter WIDTH = 8;

	input clk;
	input rst;
	input en;
	input wr;
	input rd;
	input [ADR_WIDTH-1:0] adr;
	input [WIDTH-1:0] datain;
	output[WIDTH-1:0] dataout;

	reg [WIDTH-1:0] mem [0:SIZE-1];

	// ---------------------- Datapath ---------------------------
	// mem
	always @(posedge clk) begin
		if (en == 1'b1 && wr == 1'b1)
			mem[adr] <= datain;
	end

	assign dataout = (en == 1'b1 && rd == 1'b1) ? mem[adr] : {WIDTH{1'bz}};

endmodule
