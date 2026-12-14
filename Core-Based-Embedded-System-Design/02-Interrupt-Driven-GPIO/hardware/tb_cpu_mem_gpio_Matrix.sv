module MatTB #(
    parameter firmware = "mem.hex"
);

  const time CLK_PHASE_HI = 5ns;
  const time CLK_PHASE_LO = 5ns;
  const time CLK_PERIOD = CLK_PHASE_HI + CLK_PHASE_LO;
  const time STIM_APPLICATION_DEL = CLK_PERIOD * 0.1;
  const time RESP_ACQUISITION_DEL = CLK_PERIOD * 0.9;
  const time RESET_DEL = STIM_APPLICATION_DEL;
  const int  RESET_WAIT_CYCLES = 4;

  logic clk_sys =1'b1;
  logic rst_sys_n =1'b0;
  logic [31:0] gp_inputs = 32'b0;
  wire [31:0] gp_outputs;
  logic peri_clk_in;
  assign peri_clk_in = clk_sys;

  logic peri_sync_in= 1'b0;
  wire peri_clk_out;
  wire peri_sync_out;

  // clock generation
  initial begin : clock_gen
    forever begin
      #CLK_PHASE_HI clk_sys = 1'b0;
      #CLK_PHASE_LO clk_sys = 1'b1;
    end
  end

  initial begin : reset_gen
    rst_sys_n = 1'b0;
    repeat (RESET_WAIT_CYCLES) @(posedge clk_sys);
    #RESET_DEL rst_sys_n = 1'b1;
    if ($test$plusargs("verbose")) $display("reset deasserted at %t", $time);

    #10000000;

    @(posedge clk_sys) peri_sync_in = 1'b1;
    @(posedge clk_sys) begin
      gp_inputs = 32'd2;
      peri_sync_in = 1'b0;
    end
    @(posedge clk_sys) gp_inputs = 32'd4;
    @(posedge clk_sys) gp_inputs = 32'd6;
    @(posedge clk_sys) gp_inputs = 32'd8;
    @(posedge clk_sys) gp_inputs = 32'd10;
    @(posedge clk_sys) gp_inputs = 32'd12;
    @(posedge clk_sys) gp_inputs = 32'd14;
    @(posedge clk_sys) gp_inputs = 32'd16;
    @(posedge clk_sys) gp_inputs = 32'd18;

    #10000000;
    @(posedge clk_sys) peri_sync_in = 1'b1;
    @(posedge clk_sys) peri_sync_in = 1'b0;
  end

  initial begin : timing_format
    $timeformat(-9, 0, "ns", 9);
  end

  soc_Mat #(
    .ADDRESSWIDTH(13),
    .FILE_NAME(firmware),
    .BOOT_ADDR(0),
    .PULP_XPULP(0),
    .PULP_CLUSTER(0),
    .FPU(0),
    .ZFINX(0),
    .NUM_MHPMCOUNTERS(1),
    .DM_HALTADDRESS(32'h1A110800)
  ) DUT (
    .clk_sys(clk_sys),
    .rst_sys_n (rst_sys_n),
    .gp_inputs (gp_inputs),
    .gp_outputs (gp_outputs),
    .peri_clk_in (peri_clk_in),
    .peri_sync_in (peri_sync_in),
    .peri_clk_out (peri_clk_out),
    .peri_sync_out(peri_sync_out)
  );

endmodule
