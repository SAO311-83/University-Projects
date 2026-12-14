module AVALONSOURCE #
(
  parameter integer DATA_WIDTH = 32
)
(
 //user code begin
 //(ports to comminucate with the main module)

 //user code end

  input wire clk,
  input wire rst_n,

  input wire ready,
  output wire valid,
  output wire [DATA_WIDTH-1:0] data,
  output wire start_of_packet,
  output wire end_of_packet
);




always @(posedge clk)begin
  if(~rst_n)begin
    data <= 0;
    valid <= 0;
    start_of_packet <= 0;
    end_of_packet <= 0;
  end
  else if()begin
    data <= ;
    valid <= ;
    start_of_packet <= ;
    end_of_packet <= ;
  end
end


endmodule
