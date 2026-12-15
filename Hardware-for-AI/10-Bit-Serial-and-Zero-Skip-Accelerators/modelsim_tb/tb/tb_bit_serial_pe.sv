`timescale 1ns/1ps

module tb_bit_serial_pe;
    localparam integer WEIGHT_WIDTH = 8;
    localparam integer ACC_WIDTH    = 32;
    localparam time    CLK_PERIOD   = 10ns;

    logic clk = 1'b0;
    logic rst_n = 1'b0;

    logic signed [7:0]  input_data;
    logic signed [7:0]  weight;
    logic               serial_bit;
    logic               sign_bit;
    logic [2:0]         shift_amount;
    logic [3:0]         step;
    logic signed [31:0] accumulator;
    logic signed [31:0] accumulator_next;
    logic signed [31:0] expected_partial;
    logic signed [31:0] expected_accumulator;

    integer test_index;
    integer pass_count;
    integer fail_count;

    bit_serial_pe #(
        .WEIGHT_WIDTH(WEIGHT_WIDTH),
        .ACC_WIDTH(ACC_WIDTH)
    ) dut (
        .weight(weight),
        .serial_bit(serial_bit),
        .sign_bit(sign_bit),
        .shift_amount(shift_amount),
        .accumulator(accumulator),
        .accumulator_next(accumulator_next)
    );

    always #(CLK_PERIOD/2) clk = ~clk;

    function automatic logic signed [31:0] calc_partial(
        input logic signed [7:0] w,
        input logic bit_value,
        input logic sign_value,
        input logic [2:0] sh
    );
        logic signed [31:0] w_ext;
        logic signed [31:0] shifted;
        begin
            w_ext = {{24{w[7]}}, w};
            shifted = w_ext <<< sh;
            if (!bit_value)
                calc_partial = 32'sd0;
            else if (sign_value)
                calc_partial = -shifted;
            else
                calc_partial = shifted;
        end
    endfunction

    task automatic check_vector(
        input integer signed x,
        input integer signed w,
        input integer signed expected_final
    );
        integer k;
        logic [7:0] x_bits;
        logic signed [31:0] sampled_next;
        begin
            test_index = test_index + 1;
            x_bits = x[7:0];
            input_data = x[7:0];
            weight = w[7:0];

            for (k = 0; k < 8; k = k + 1) begin
                @(negedge clk);
                step = k[3:0];
                serial_bit = x_bits[k];
                sign_bit = (k == 7);
                shift_amount = k[2:0];
                expected_partial = calc_partial(weight, serial_bit, sign_bit, shift_amount);
                expected_accumulator = accumulator + expected_partial;
                #1;

                if (accumulator_next !== expected_accumulator) begin
                    $error("PE mismatch: test=%0d x=%0d w=%0d bit=%0d serial=%0b expected_next=%0d got=%0d",
                           test_index, x, w, k, serial_bit,
                           $signed(expected_accumulator), $signed(accumulator_next));
                    fail_count = fail_count + 1;
                end

                sampled_next = accumulator_next;
                @(posedge clk);
                #1 accumulator = sampled_next;
            end

            if ($signed(accumulator) !== expected_final) begin
                $error("FINAL mismatch: test=%0d x=%0d w=%0d expected=%0d got=%0d",
                       test_index, x, w, expected_final, $signed(accumulator));
                fail_count = fail_count + 1;
            end else begin
                $display("PASS bit-serial: x=%0d w=%0d final_acc=%0d (8 cycles)",
                         x, w, $signed(accumulator));
                pass_count = pass_count + 1;
            end
        end
    endtask

    initial begin
        input_data = '0;
        weight = '0;
        serial_bit = 1'b0;
        sign_bit = 1'b0;
        shift_amount = '0;
        step = '0;
        accumulator = -32'sd317;
        expected_partial = '0;
        expected_accumulator = accumulator;
        test_index = 0;
        pass_count = 0;
        fail_count = 0;

        repeat (2) @(posedge clk);
        rst_n = 1'b1;

        // These are the same cumulative vectors used in the project report.
        check_vector(   0, -128,   -317);
        check_vector(   1,  127,   -190);
        check_vector(  -1,   73,   -263);
        check_vector( 127, -128, -16519);
        check_vector(-128, -127,   -263);
        check_vector(  37,  -19,   -966);
        check_vector( -42,   31,  -2268);

        serial_bit = 1'b0;
        sign_bit = 1'b0;
        step = 4'hF;
        repeat (2) @(posedge clk);

        $display("--------------------------------------------------");
        $display("Bit-Serial summary: PASS=%0d FAIL=%0d", pass_count, fail_count);
        if (fail_count != 0)
            $fatal(1, "Bit-Serial unit test failed");
        else
            $display("ALL BIT-SERIAL TESTS PASSED");
        $finish;
    end
endmodule
