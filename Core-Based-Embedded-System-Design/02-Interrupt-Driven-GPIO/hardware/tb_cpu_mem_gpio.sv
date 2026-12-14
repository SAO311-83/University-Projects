`timescale 1ns/1ns

module tb_cpu_mem_gpio #(
    parameter firmware = "../sw/mem.hex"
);

    logic clk;
    logic rst_n;

    logic [31:0] tb_port_in;
    logic [31:0] tb_port_out;

    // ------------------------------------------------------------
    // Debug wires for waveform
    // ------------------------------------------------------------
    wire [31:0] gpio_input_value  = tb_port_in;
    wire [31:0] gpio_output_value = tb_port_out;

    wire gpio_selected_req = dut.gpio_bus_req;
    wire gpio_grant        = dut.gpio_bus_gnt;
    wire gpio_response_vld = dut.gpio_bus_rvalid;
    wire [31:0] gpio_read_data = dut.gpio_bus_rdata;

    wire gpio_write_enable = dut.data_we;
    wire [31:0] gpio_addr  = dut.data_addr;
    wire [31:0] gpio_wdata = dut.data_wdata;

    wire cpu_irq_line = dut.irq_external;
    wire cpu_irq_ack  = dut.irq_ack;

    wire [7:0]  gpio_ctrl_reg   = dut.u_gpio.reg_cfg_ctl;
    wire [7:0]  gpio_status_reg = dut.u_gpio.reg_cfg_sts;
    wire [31:0] gpio_in_reg     = dut.u_gpio.reg_in;
    wire [31:0] gpio_out_reg    = dut.u_gpio.reg_out;

    // ------------------------------------------------------------
    // DUT
    // ------------------------------------------------------------
    system_cpu_mem_io #(
        .ADDRESSWIDTH (13),
        .FILE_NAME    (firmware)
    ) dut (
        .clk         (clk),
        .rst_n       (rst_n),
        .tb_port_in  (tb_port_in),
        .tb_port_out (tb_port_out)
    );

    // ------------------------------------------------------------
    // Clock
    // ------------------------------------------------------------
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // ------------------------------------------------------------
    // Stimulus
    // ------------------------------------------------------------
    initial begin
        rst_n      = 1'b0;
        tb_port_in = 32'd0;

        repeat (15) @(posedge clk);

        rst_n = 1'b1;
        $display("[%0t] [SYSTEM] Reset Released.", $time);

        repeat (100) @(posedge clk);

        @(posedge clk);
        tb_port_in = 32'd10;
        $display("[%0t] [GPIO_IN] Input set to 10.", $time);

        #5000;

        $display("[%0t] [SYSTEM] Simulation Finished.", $time);
        $display("[%0t] [GPIO_OUT] Output = 0x%08h", $time, tb_port_out);

        $stop;
    end

endmodule
