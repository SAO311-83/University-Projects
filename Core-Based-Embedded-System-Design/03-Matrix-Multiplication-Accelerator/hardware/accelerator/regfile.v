module regfile ( clk, rst, en, wr, rd, adr, datain, dataout );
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

	integer i;

	// ---------------------- Datapath ---------------------------
	// mem
	always @(posedge clk) begin
		if (rst)
			for (i=0; i<SIZE; i=i+1)
				mem[i] <= 0;
		else if (en == 1'b1 && wr == 1'b1)
			mem[adr] <= datain;
	end

	assign dataout = (en == 1'b1 && rd == 1'b1) ? mem[adr] : {WIDTH{1'bz}};

endmodule
