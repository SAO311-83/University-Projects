module BaudTickGen #(
  parameter ClkFrequency = 50000000,
    parameter Baud = 115200,
    parameter Oversampling = 1
) (
    input clk,
    input enable,
    output reg tick
);



    reg [8:0] counter = 8'b0;
    wire [8:0] max_count;

    assign max_count = ClkFrequency / (Baud * Oversampling);

    always @(posedge clk) begin
        if (enable)begin
      if (counter == max_count - 1) begin
        counter <= 1'b0;
        tick <= 1'b1;
      end
      else begin
        counter <= counter + 1;
        tick <= 1'b0;
      end
    end
    end
endmodule
