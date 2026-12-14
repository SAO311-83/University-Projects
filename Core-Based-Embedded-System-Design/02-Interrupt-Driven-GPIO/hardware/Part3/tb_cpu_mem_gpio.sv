`timescale 1ns/1ns

module tb_cpu_mem_gpio();
    logic clk, rst_n;
    logic [31:0] tb_port_in;

    wire [31:0] gpio_input_val = tb_port_in;
    wire [31:0] gpio_output_val = dut.u_gpio.port_out;
    wire gpio_req= dut.data_req_gpio;
    wire gpio_gnt= dut.data_gnt_gpio;
    wire gpio_valid = dut.data_rvalid_gpio;
    wire gpio_we = dut.data_we;
    wire cpu_irq_line = dut.irq_external;
    wire cpu_irq_ack = dut.irq_ack;

    system_cpu_mem #(.ADDRESSWIDTH(13)) dut (
        .clk(clk),
        .rst_n(rst_n),
        .tb_port_in(tb_port_in)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        rst_n = 0;
        tb_port_in = 32'd0;

        repeat (15) @(posedge clk);
        rst_n = 1;
        $display("[%0t] [SYSTEM] Reset Released.", $time);

        repeat (100) @(posedge clk);

        @(posedge clk);
        tb_port_in = 32'd10;
        $display("[%0t] [GPIO_IN] Input set to 10.", $time);

        #5000;

        $display("[%0t] [SYSTEM] Simulation Finished.", $time);
        $stop;
    end

endmodule
