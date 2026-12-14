module comparator (datain_1, datain_2, eq);
	parameter WIDTH = 8;

	input [WIDTH-1:0] datain_1;
	input [WIDTH-1:0] datain_2;
	output eq;

	assign eq = (datain_1 == datain_2) ? 1'b1 : 1'b0;
endmodule
