module soc_Mat #(
    parameter ADDRESSWIDTH = 13,
    parameter FILE_NAME = "mem.hex",
    parameter BOOT_ADDR = 0,//'h180,
    parameter PULP_XPULP = 0,
    parameter PULP_CLUSTER = 0,
    parameter FPU = 0,
    parameter ZFINX = 0,
    parameter NUM_MHPMCOUNTERS = 1,
    parameter DM_HALTADDRESS = 32'h1A110800
)
(
    input logic clk_sys,
    input logic rst_sys_n,
    input logic [31:0] gp_inputs,
    output logic [31:0] gp_outputs,

    input logic peri_clk_in,
    input logic peri_sync_in,
    output logic peri_clk_out,
    output logic peri_sync_out
);

    logic fetch_en_sig = 1'b1;
    logic ifetch_req;
    logic ifetch_gnt;
    logic ifetch_rvalid;
    logic [31:0] ifetch_addr;
    logic [31:0] ifetch_rdata;

    logic lsu_req;
    logic lsu_gnt;
    logic lsu_rvalid;
    logic [31:0] lsu_addr;
    logic lsu_we;
    logic [3:0] lsu_be;
    logic [31:0] lsu_rdata;
    logic [31:0] lsu_wdata;

    logic lsu_req_dmem;
    logic lsu_gnt_dmem;
    logic lsu_rvalid_dmem;
    logic [31:0] lsu_rdata_dmem;

    logic intr_ack;
    logic [4:0] intr_id_out;
    logic intr_soft = 1'b0;
    logic intr_tmr = 1'b0;
    logic intr_ext;
    logic [15:0] intr_fast = 16'b0;

    logic core_sleep_status;
    logic sel_imem, sel_dmem;
    logic lsu_req_peri;
    logic lsu_gnt_peri;
    logic lsu_rvalid_peri;
    logic [31:0] lsu_rdata_peri;

    // cpu core
    cv32e40p_top #(
        .FPU(FPU),
        .FPU_ADDMUL_LAT (0),
        .FPU_OTHERS_LAT (0),
        .ZFINX (ZFINX),
        .NUM_MHPMCOUNTERS(NUM_MHPMCOUNTERS)
    ) riscv_core_inst (
        .clk_i (clk_sys),
        .rst_ni(rst_sys_n),
        .pulp_clock_en_i(1'b1),
        .scan_cg_en_i   (1'b0),
        .boot_addr_i(BOOT_ADDR),
        .mtvec_addr_i (32'h0),
        .dm_halt_addr_i (DM_HALTADDRESS),
        .hart_id_i (32'h0),
        .dm_exception_addr_i(32'h0),
        .instr_addr_o  (ifetch_addr),
        .instr_req_o(ifetch_req),
        .instr_rdata_i (ifetch_rdata),
        .instr_gnt_i(ifetch_gnt),
        .instr_rvalid_i(ifetch_rvalid),
        .data_addr_o  (lsu_addr),
        .data_wdata_o (lsu_wdata),
        .data_we_o (lsu_we),
        .data_req_o (lsu_req),
        .data_be_o (lsu_be),
        .data_rdata_i (lsu_rdata),
        .data_gnt_i (lsu_gnt),
        .data_rvalid_i(lsu_rvalid),
        .irq_i ({intr_fast, 4'b0, intr_ext, 3'b0, intr_tmr, 3'b0, intr_soft, 3'b0}),
        .irq_ack_o(intr_ack),
        .irq_id_o (intr_id_out),
        .debug_req_i (1'b0),
        .debug_havereset_o(),
        .debug_running_o (),
        .debug_halted_o (),
        .fetch_enable_i(fetch_en_sig),
        .core_sleep_o (core_sleep_status)
    );

    // instruction memory
    instr_memory #(
        .ADDRESSWIDTH(ADDRESSWIDTH),
        .FILE_NAME(FILE_NAME)
	) InstructionMem (
        .clk(clk_sys),
        .rst_n (rst_sys_n),
        .instr_addr_i(ifetch_addr[ADDRESSWIDTH - 1:0]),
        .instr_req_i(ifetch_req),
        .instr_rdata_o (ifetch_rdata),
        .instr_gnt_o(ifetch_gnt),
        .instr_rvalid_o(ifetch_rvalid)
    );

    // data memory
    data_memory #(
        .ADDRESSWIDTH(ADDRESSWIDTH)
	) DataMem (
        .clk(clk_sys),
        .rst_n (rst_sys_n),
        .data_addr_i (lsu_addr[ADDRESSWIDTH - 1:0]),
        .data_wdata_i (lsu_wdata),
        .data_we_i (lsu_we),
        .data_req_i (lsu_req_dmem),
        .data_be_i (lsu_be),
        .data_rdata_o (lsu_rdata_dmem),
        .data_gnt_o (lsu_gnt_dmem),
        .data_rvalid_o(lsu_rvalid_dmem)
    );

    AddressDecoder AddressDecoder(
        .clk_sys(clk_sys), .rst_sys_n(rst_sys_n),
        .lsu_addr(lsu_addr),
        .lsu_req_core(lsu_req),
        .lsu_gnt_dmem(lsu_gnt_dmem), .lsu_rvalid_dmem(lsu_rvalid_dmem),
        .lsu_rdata_dmem(lsu_rdata_dmem),
        .lsu_req_dmem(lsu_req_dmem),
        .lsu_rvalid_core(lsu_rvalid), .lsu_gnt_core(lsu_gnt),
        .lsu_rdata_core(lsu_rdata),
        .lsu_gnt_peri(lsu_gnt_peri),
        .lsu_rvalid_peri(lsu_rvalid_peri),
        .lsu_rdata_peri(lsu_rdata_peri),
        .lsu_req_peri(lsu_req_peri)
    );

    gpio_mat #(.ADDRESSWIDTH(ADDRESSWIDTH)) GPIOMat(
        .clk(clk_sys),
        .rst(~rst_sys_n),
        .cs(lsu_req_peri),
        .rd(~lsu_we),
        .wr(lsu_we),
        .data_be_i(lsu_be),
        .address(lsu_addr[ADDRESSWIDTH-1:0]),
        .datain(lsu_wdata),
        .dataout(lsu_rdata_peri),
        .data_valid_o(lsu_rvalid_peri),
        .data_req_i(lsu_req_peri),
        .data_gnt_o(lsu_gnt_peri),
        .irq_o(intr_ext),
        .irq_ack_i(intr_ack),

        .port_in(gp_inputs),
        .pclk_i(peri_clk_in),
        .psync_i(peri_sync_in),
        .port_out(gp_outputs),
        .pclk_o(peri_clk_out),
        .psync_o(peri_sync_out)
    );

endmodule

module AddressDecoder #(
    parameter DMEM_BASE = 32'h0000,
    parameter DMEM_END  = 32'h1fff,
    parameter PERI_BASE = 32'h2000,
    parameter PERI_END  = 32'h3fff
)(
    input clk_sys, rst_sys_n,
    input [31:0] lsu_addr,
    input lsu_req_core,

    input lsu_gnt_dmem, lsu_rvalid_dmem,
    input [31:0] lsu_rdata_dmem,

    output logic lsu_req_dmem,
    output logic lsu_rvalid_core, lsu_gnt_core,
    output logic [31:0] lsu_rdata_core,

    input lsu_gnt_peri,
    input lsu_rvalid_peri,
    input [31:0] lsu_rdata_peri,
    output logic lsu_req_peri
);

    logic [31 :0] lsu_addr_delayed;

    always @(posedge clk_sys, negedge rst_sys_n) begin
        if (!rst_sys_n) begin
            lsu_addr_delayed <= 32'd0;
        end
        else
            lsu_addr_delayed <= lsu_addr;
    end

    always @(lsu_addr_delayed, lsu_rvalid_dmem, lsu_rdata_dmem, lsu_rvalid_peri, lsu_rdata_peri) begin
        {lsu_rvalid_core, lsu_rdata_core} = 33'd0;

        if ((lsu_addr_delayed >= DMEM_BASE) && (lsu_addr_delayed <= DMEM_END)) begin
            lsu_rvalid_core = lsu_rvalid_dmem;
            lsu_rdata_core  = lsu_rdata_dmem;
        end
        else if ((lsu_addr_delayed >= PERI_BASE) && (lsu_addr_delayed <= PERI_END)) begin
            lsu_rvalid_core = lsu_rvalid_peri;
            lsu_rdata_core  = lsu_rdata_peri;
        end
    end

    always @(lsu_addr, lsu_req_core, lsu_gnt_dmem, lsu_gnt_peri) begin
        {lsu_req_dmem, lsu_req_peri, lsu_gnt_core} = 3'd0;

        if ((lsu_addr >= DMEM_BASE) && (lsu_addr <= DMEM_END)) begin
            lsu_req_dmem = lsu_req_core;
            lsu_gnt_core = lsu_gnt_dmem;
        end
        else if ((lsu_addr >= PERI_BASE) && (lsu_addr <= PERI_END)) begin
            lsu_req_peri = lsu_req_core;
            lsu_gnt_core = lsu_gnt_peri;
        end
    end

endmodule
