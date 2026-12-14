module system_cpu_mem_io #(
    parameter ADDRESSWIDTH = 13,
    parameter FILE_NAME = "mem.hex",
    parameter BOOT_ADDR = 0,
    parameter PULP_XPULP = 0,
    parameter PULP_CLUSTER = 0,
    parameter FPU = 0,
    parameter ZFINX = 0,
    parameter NUM_MHPMCOUNTERS = 1,
    parameter DM_HALTADDRESS = 32'h1A110800
)(
    input logic clk,
    input logic rst_n,
    input logic [31:0] tb_port_in,
    output logic [31:0] tb_port_out = GPIOout
);

    logic fetch_enable_i = 1'b1;
    logic instr_req;
    logic instr_gnt;
    logic instr_rvalid;
    logic [31:0] instr_addr;
    logic [31:0] instr_rdata;

    logic data_req;
    logic data_gnt;
    logic data_rvalid;
    logic [31:0] data_addr;
    logic data_we;
    logic [3:0] data_be;
    logic [31:0] data_rdata;
    logic [31:0] data_wdata;

    logic data_req_dm;
    logic data_gnt_dm;
    logic data_rvalid_dm;
    logic [31:0] data_rdata_dm;

    logic data_req_gpio;
    logic data_gnt_gpio;
    logic data_rvalid_gpio;
    logic [31:0] data_rdata_gpio;
    logic [31:0] GPIOout;

    logic irq_ack;
    logic [4:0] irq_id_out;
    logic irq_software = 1'b0;
    logic irq_timer= 1'b0;
    logic irq_external;
    logic [15:0] irq_fast= 16'b0;

    logic core_sleep_o;

    cv32e40p_top #(
        .FPU(FPU),
        .FPU_ADDMUL_LAT(0),
        .FPU_OTHERS_LAT(0),
        .ZFINX (ZFINX),
        .NUM_MHPMCOUNTERS(NUM_MHPMCOUNTERS)
    ) cpu_i (
        .clk_i(clk),
        .rst_ni(rst_n),
        .pulp_clock_en_i(1'b1),
        .scan_cg_en_i(1'b0),
        .boot_addr_i (BOOT_ADDR),
        .mtvec_addr_i  (32'h0),
        .dm_halt_addr_i  (DM_HALTADDRESS),
        .hart_id_i (32'h0),
        .dm_exception_addr_i (32'h0),

        .instr_addr_o (instr_addr),
        .instr_req_o (instr_req),
        .instr_rdata_i (instr_rdata),
        .instr_gnt_i (instr_gnt),
        .instr_rvalid_i (instr_rvalid),
        .data_addr_o (data_addr),
        .data_wdata_o (data_wdata),
        .data_we_o (data_we),
        .data_req_o (data_req),
        .data_be_o (data_be),
        .data_rdata_i(data_rdata),
        .data_gnt_i (data_gnt),
        .data_rvalid_i(data_rvalid),
        .irq_i ({irq_fast, 4'b0, irq_external, 3'b0, irq_timer, 3'b0, irq_software, 3'b0}),
        .irq_ack_o (irq_ack),
        .irq_id_o (irq_id_out),
        .debug_req_i (1'b0),
        .debug_havereset_o (),
        .debug_running_o(),
        .debug_halted_o(),
        .fetch_enable_i(fetch_enable_i),
        .core_sleep_o(core_sleep_o)
    );

    instr_memory #(
        .ADDRESSWIDTH(ADDRESSWIDTH),
        .FILE_NAME(FILE_NAME)
    ) inst_mem (
        .clk (clk),
        .rst_n(rst_n),
        .instr_addr_i (instr_addr[ADDRESSWIDTH-1:0]),
        .instr_req_i (instr_req),
        .instr_rdata_o (instr_rdata),
        .instr_gnt_o (instr_gnt),
        .instr_rvalid_o(instr_rvalid)
    );

    data_memory #(
        .ADDRESSWIDTH(ADDRESSWIDTH)
    ) data_mem (
        .clk (clk),
        .rst_n (rst_n),
        .data_addr_i(data_addr[ADDRESSWIDTH-1:0]),
        .data_wdata_i(data_wdata),
        .data_we_i(data_we),
        .data_req_i(data_req_dm),
        .data_be_i(data_be),
        .data_rdata_o (data_rdata_dm),
        .data_gnt_o (data_gnt_dm),
        .data_rvalid_o (data_rvalid_dm)
    );

    memory_map_control memory_map_control_inst (
        .clk(clk),
        .rst_n (rst_n),
        .data_addr(data_addr),
        .data_req_cpu(data_req),
        .data_gnt_dm (data_gnt_dm),
        .data_rvalid_dm (data_rvalid_dm),
        .data_rdata_dm(data_rdata_dm),
        .data_req_dm (data_req_dm),
        .data_rvalid_cpu (data_rvalid),
        .data_gnt_cpu(data_gnt),
        .data_rdata_cpu (data_rdata),
        .data_gnt_gpio(data_gnt_gpio),
        .data_rvalid_gpio (data_rvalid_gpio),
        .data_rdata_gpio(data_rdata_gpio),
        .data_req_gpio (data_req_gpio)
    );

    gpio2 u_gpio (
        .clk(clk),
        .rst(~rst_n),
        .cs (data_req_gpio),
        .rd (~data_we),
        .wr (data_we),
        .data_be_i(data_be),
        .address(data_addr[3:0]),
        .datain (data_wdata),
        .dataout (data_rdata_gpio),
        .data_valid_o (data_rvalid_gpio),
        .data_req_i(data_req_gpio),
        .data_gnt_o (data_gnt_gpio),
        .irq_o(irq_external),
        .irq_ack_i(irq_ack),
        .port_in (tb_port_in),
        .port_out (GPIOout)
    );

endmodule


module memory_map_control #(
    parameter DM_BASE = 32'h0000,
    parameter DM_END = 32'h1fff,
    parameter gpio_BASE =32'h2000,
    parameter gpio_END= 32'h200f
)(
    input clk, rst_n,
    input [31:0] data_addr,
    input data_req_cpu,
    input data_gnt_dm, data_rvalid_dm,
    input [31:0] data_rdata_dm,

    output logic data_req_dm,
    output logic data_rvalid_cpu, data_gnt_cpu,
    output logic [31:0] data_rdata_cpu,

    input data_gnt_gpio,
    input data_rvalid_gpio,
    input [31:0] data_rdata_gpio,

    output logic data_req_gpio
);
    logic [31:0] data_addr_old;
    always @(posedge clk, negedge rst_n) begin
        if (!rst_n) begin
            data_addr_old <= 32'd0;
        end
        else
            data_addr_old <= data_addr;
    end

    always @(data_addr_old, data_rvalid_dm, data_rdata_dm, data_rvalid_gpio, data_rdata_gpio) begin
        {data_rvalid_cpu, data_rdata_cpu} = 33'd0;

        if ((data_addr_old >= DM_BASE) && (data_addr_old <= DM_END)) begin
            data_rvalid_cpu = data_rvalid_dm;
            data_rdata_cpu  = data_rdata_dm;
        end
        else if ((data_addr_old >= gpio_BASE) && (data_addr_old <= gpio_END)) begin
            data_rvalid_cpu = data_rvalid_gpio;
            data_rdata_cpu  = data_rdata_gpio;
        end
    end

    always @(data_addr, data_req_cpu, data_gnt_dm, data_gnt_gpio) begin
         {data_req_dm, data_req_gpio, data_gnt_cpu} = 3'd0;

        if ((data_addr >= DM_BASE) && (data_addr <= DM_END)) begin
            data_req_dm = data_req_cpu;
            data_gnt_cpu = data_gnt_dm;
        end
        else if ((data_addr >= gpio_BASE) && (data_addr <= gpio_END)) begin
            data_req_gpio = data_req_cpu;
            data_gnt_cpu = data_gnt_gpio;
        end
    end
endmodule
