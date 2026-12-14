//
module adder_tree ( datains, dataout );
	parameter WIDTH = 32;
	parameter LEVEL = 2;			// level 1: 2 inputs, level 2: 4 inputs, level 3: 8 inputs
	parameter NUM_INP = 1<<LEVEL;	// 2^level

	input [NUM_INP*WIDTH-1:0] datains;
	output [WIDTH-1:0] dataout;

	wire [WIDTH-1:0] s [0:LEVEL][0:NUM_INP-1];

	genvar i, j;

	generate
		for (j=0; j<(NUM_INP); j=j+1) begin:INPUTS_PARTITIONING
			assign s[0][j] = datains[(j+1)*WIDTH-1:j*(WIDTH)];
		end
	endgenerate

	generate
		for (i=0; i<LEVEL; i=i+1) begin:LEVELS_ROWS
			for (j=0; j<NUM_INP; j=j+(1<<(i+1))) begin:INPUTS_COLS
				assign s[i+1][j] = s[i][j] + s[i][j+(1<<(i))];
			end
		end
	endgenerate

	assign dataout = s[LEVEL][0];

endmodule
