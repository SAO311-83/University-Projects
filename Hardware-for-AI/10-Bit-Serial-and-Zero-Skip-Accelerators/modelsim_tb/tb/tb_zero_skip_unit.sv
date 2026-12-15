`timescale 1ns/1ps

module tb_zero_skip_unit;
    localparam time CLK_PERIOD = 10ns;

    logic clk = 1'b0;
    logic rst_n = 1'b0;
    logic load;
    logic consume;
    logic signed [7:0] input_data;
    logic signed [7:0] weight;

    logic [7:0] remaining_bits;
    logic valid;
    logic [2:0] shift_amount;
    logic last_one;

    logic signed [31:0] accumulator;
    logic signed [31:0] accumulator_next;
    logic signed [31:0] expected_partial;
    logic signed [31:0] expected_accumulator;
    logic [7:0] expected_remaining;
    logic [2:0] expected_shift;
    integer cycle_count;
    integer expected_cycles;
    integer test_index;
    integer pass_count;
    integer fail_count;

    zero_skip_serializer serializer (
        .clk(clk),
        .rst_n(rst_n),
        .load(load),
        .consume(consume),
        .parallel_input(input_data),
        .remaining_bits(remaining_bits),
        .valid(valid),
        .shift_amount(shift_amount),
        .last_one(last_one)
    );

    bit_serial_pe pe (
        .weight(weight),
        .serial_bit(valid),
        .sign_bit(shift_amount == 3'd7),
        .shift_amount(shift_amount),
        .accumulator(accumulator),
        .accumulator_next(accumulator_next)
    );

    always #(CLK_PERIOD/2) clk = ~clk;

    function automatic integer popcount8(input logic [7:0] value);
        integer i;
        begin
            popcount8 = 0;
            for (i = 0; i < 8; i = i + 1)
                popcount8 = popcount8 + value[i];
        end
    endfunction

    function automatic logic [2:0] lsb_index(input logic [7:0] value);
        integer i;
        logic found;
        begin
            lsb_index = 3'd0;
            found = 1'b0;
            for (i = 0; i < 8; i = i + 1) begin
                if (!found && value[i]) begin
                    lsb_index = i[2:0];
                    found = 1'b1;
                end
            end
        end
    endfunction

    function automatic logic signed [31:0] calc_partial(
        input logic signed [7:0] w,
        input logic [2:0] sh
    );
        logic signed [31:0] w_ext;
        logic signed [31:0] shifted;
        begin
            w_ext = {{24{w[7]}}, w};
            shifted = w_ext <<< sh;
            calc_partial = (sh == 3'd7) ? -shifted : shifted;
        end
    endfunction

    task automatic check_vector(
        input integer signed x,
        input integer signed w,
        input integer signed expected_final
    );
        logic signed [31:0] sampled_next;
        logic sampled_last;
        begin
            test_index = test_index + 1;
            input_data = x[7:0];
            weight = w[7:0];
            expected_remaining = x[7:0];
            expected_cycles = popcount8(x[7:0]);
            cycle_count = 0;

            @(negedge clk);
            load = 1'b1;
            consume = 1'b0;
            @(posedge clk);
            #1;
            @(negedge clk);
            load = 1'b0;
            consume = 1'b1;

            while (valid) begin
                #1;
                expected_shift = lsb_index(expected_remaining);

                if (shift_amount !== expected_shift) begin
                    $error("SHIFT mismatch: test=%0d x=%0d remaining=0x%02h expected=%0d got=%0d",
                           test_index, x, expected_remaining, expected_shift, shift_amount);
                    fail_count = fail_count + 1;
                end

                if (remaining_bits !== expected_remaining) begin
                    $error("REMAINING mismatch: expected=0x%02h got=0x%02h",
                           expected_remaining, remaining_bits);
                    fail_count = fail_count + 1;
                end

                expected_partial = calc_partial(weight, shift_amount);
                expected_accumulator = accumulator + expected_partial;
                sampled_next = accumulator_next;
                sampled_last = last_one;

                if (sampled_next !== expected_accumulator) begin
                    $error("ACC mismatch: test=%0d shift=%0d expected_next=%0d got=%0d",
                           test_index, shift_amount,
                           $signed(expected_accumulator), $signed(sampled_next));
                    fail_count = fail_count + 1;
                end

                if (sampled_last !== (popcount8(expected_remaining) == 1)) begin
                    $error("LAST_ONE mismatch: remaining=0x%02h expected=%0b got=%0b",
                           expected_remaining,
                           (popcount8(expected_remaining) == 1), sampled_last);
                    fail_count = fail_count + 1;
                end

                @(posedge clk);
                #1;
                accumulator = sampled_next;
                expected_remaining[expected_shift] = 1'b0;
                cycle_count = cycle_count + 1;

                @(negedge clk);
            end

            consume = 1'b0;

            if (cycle_count != expected_cycles) begin
                $error("CYCLE mismatch: x=%0d expected_popcount=%0d got_cycles=%0d",
                       x, expected_cycles, cycle_count);
                fail_count = fail_count + 1;
            end

            if ($signed(accumulator) !== expected_final) begin
                $error("FINAL mismatch: x=%0d w=%0d expected=%0d got=%0d",
                       x, w, expected_final, $signed(accumulator));
                fail_count = fail_count + 1;
            end else begin
                $display("PASS zero-skip: x=%0d (0x%02h) w=%0d cycles=%0d final_acc=%0d",
                         x, x[7:0], w, cycle_count, $signed(accumulator));
                pass_count = pass_count + 1;
            end
        end
    endtask

    initial begin
        load = 1'b0;
        consume = 1'b0;
        input_data = '0;
        weight = '0;
        accumulator = 32'sd211;
        expected_partial = '0;
        expected_accumulator = accumulator;
        expected_remaining = '0;
        expected_shift = '0;
        cycle_count = 0;
        test_index = 0;
        pass_count = 0;
        fail_count = 0;

        repeat (3) @(posedge clk);
        rst_n = 1'b1;

        // Cumulative vectors from the project report.
        check_vector(   0,    0,   211); // popcount 0
        check_vector(   1,  127,   338); // positions [0]
        check_vector(   2,  -73,   192); // positions [1]
        check_vector(  85,   19,  1807); // positions [0,2,4,6]
        check_vector(  -1,  -11,  1818); // positions [0..7]
        check_vector(-128,   31, -2150); // position [7]
        check_vector( -42,  -37,  -596); // 0xD6: [1,2,4,6,7]

        repeat (2) @(posedge clk);
        $display("--------------------------------------------------");
        $display("Zero-Skip summary: PASS=%0d FAIL=%0d", pass_count, fail_count);
        if (fail_count != 0)
            $fatal(1, "Zero-Skip unit test failed");
        else
            $display("ALL ZERO-SKIP TESTS PASSED");
        $finish;
    end
endmodule
