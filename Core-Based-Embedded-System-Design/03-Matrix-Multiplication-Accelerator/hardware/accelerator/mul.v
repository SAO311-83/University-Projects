module mul ( clk, rst, en, W, inAct, outAct );
	parameter w_width = 8;
	parameter act_width = 16;

	input clk;
	input rst;
	input en;
	input [w_width-1:0] W;
	input [act_width-1:0] inAct;
	output reg[act_width-1:0] outAct;

	wire [act_width+w_width-1:0] p;

	assign p = W * inAct;

	always @(posedge clk) begin
		if (rst)
			outAct <= 0;
		else if (en)
			outAct <= p[act_width-1:0];
	end
endmodule
