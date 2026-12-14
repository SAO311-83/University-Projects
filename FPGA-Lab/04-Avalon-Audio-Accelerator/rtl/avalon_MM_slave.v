module AVS_AVALONSLAVE #
(
  parameter integer AVS_AVALONSLAVE_DATA_WIDTH = 32,
  parameter integer AVS_AVALONSLAVE_ADDRESS_WIDTH = 2
)
(
	 // user ports begin
	 //(ports to comminucate with the main module)

	 // user ports end

  // dont change these ports
  input wire CSI_CLOCK_CLK,
  input wire CSI_CLOCK_RESET_N,
  input wire [AVS_AVALONSLAVE_ADDRESS_WIDTH - 1:0] AVS_AVALONSLAVE_ADDRESS,
  input wire AVS_AVALONSLAVE_READ,
  input wire AVS_AVALONSLAVE_WRITE,
  output reg [AVS_AVALONSLAVE_DATA_WIDTH - 1:0] AVS_AVALONSLAVE_READDATA,
  input wire [AVS_AVALONSLAVE_DATA_WIDTH - 1:0] AVS_AVALONSLAVE_WRITEDATA,
  input done,
  output start,
  output[18:0] size,
  output [10:0] num,
  output [31:0] addr
);

  reg [AVS_AVALONSLAVE_DATA_WIDTH - 1:0] slv_reg0 ;
  reg [AVS_AVALONSLAVE_DATA_WIDTH - 1:0] slv_reg1 ;
  reg [AVS_AVALONSLAVE_DATA_WIDTH - 1:0] slv_reg2 ;
  reg [AVS_AVALONSLAVE_DATA_WIDTH - 1:0] slv_reg3 ;



  always @(posedge CSI_CLOCK_CLK)
  begin
    if(CSI_CLOCK_RESET_N == 0)
    begin
      slv_reg0 <= 0;
      slv_reg1 <= 0;
      slv_reg2 <= 0;
      slv_reg3 <= 0;
    end
    else if(AVS_AVALONSLAVE_WRITE)
    begin
      case(AVS_AVALONSLAVE_ADDRESS)
      0: slv_reg0 <= AVS_AVALONSLAVE_WRITEDATA;
      1: slv_reg1 <= AVS_AVALONSLAVE_WRITEDATA;
      2: slv_reg2 <= AVS_AVALONSLAVE_WRITEDATA;
      3: slv_reg3 <= AVS_AVALONSLAVE_WRITEDATA;
      endcase
    end
		//user code begin
		else if (done)
      slv_reg0 <= {1'b1, slv_reg0[30:0]};
		//user code end
  end


 always @(*)begin
 case(AVS_AVALONSLAVE_ADDRESS)
      0: AVS_AVALONSLAVE_READDATA <= slv_reg0;
      1: AVS_AVALONSLAVE_READDATA <= slv_reg1;
      2: AVS_AVALONSLAVE_READDATA <= slv_reg2;
      3: AVS_AVALONSLAVE_READDATA <= slv_reg3;
      default: AVS_AVALONSLAVE_READDATA <= slv_reg3;
      endcase
  end
	//user code begin
  assign start = slv_reg0[0];
	assign size = slv_reg0[30:12];
  assign num = slv_reg0[11:1];
  assign addr	= slv_reg2; // Left address
	//user code end
endmodule
