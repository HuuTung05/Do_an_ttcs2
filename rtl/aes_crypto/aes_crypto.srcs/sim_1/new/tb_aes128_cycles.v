
`timescale 1ns / 1ps

module tb_aes128_cycles;

    reg clk = 0;
    reg reset_n = 0;
    reg init = 0;
    reg next = 0;

    reg [127:0] key = 0;
    reg [127:0] block = 0;

    wire ready;
    wire [127:0] result;
    wire result_valid;

    integer tick = 0;
    integer top_start = -1;
    integer core_start = -1;

    always #5 clk = ~clk;

    aes128_enc_wrap dut (
        .clk(clk),
        .reset_n(reset_n),
        .init(init),
        .next(next),
        .key(key),
        .block(block),
        .ready(ready),
        .result(result),
        .result_valid(result_valid)
    );

    always @(posedge clk) begin
        if (!reset_n) begin
            tick = 0;
            top_start = -1;
            core_start = -1;
        end
        else begin
            tick = tick + 1;

            if (next === 1'b1 &&
                ready === 1'b1 &&
                top_start < 0) begin

                top_start = tick;
            end

            if (dut.core.next === 1'b1 &&
                dut.core.ready === 1'b1 &&
                core_start < 0) begin

                core_start = tick;
            end
        end
    end

    always @(negedge clk) begin
        if (reset_n) begin

            if (core_start >= 0 &&
                dut.core.result_valid === 1'b1) begin

                $display("AES CORE CYCLES    = %0d",
                         tick - core_start);

                core_start = -1;
            end

            if (top_start >= 0 &&
                result_valid === 1'b1) begin

                $display("AES WRAPPER CYCLES = %0d",
                         tick - top_start);

                top_start = -1;
            end
        end
    end

    task run_test;
        input integer test_id;
        input [127:0] test_key;
        input [127:0] test_pt;
        input [127:0] expected_ct;

        time init_start;
        time init_end;
        time enc_start;
        time enc_end;

        integer init_cycles;
        integer enc_cycles;

        begin
            $display("--------------------------------------");
            $display("START AES TEST %0d", test_id);
            $display("Waiting for READY...");

            wait (ready === 1'b1);

            $display("READY received");

            @(negedge clk);
            key = test_key;
            block = test_pt;
            init = 1'b1;

            $display("Sending INIT...");

            @(posedge clk);
            init_start = $time;

            @(negedge clk);
            init = 1'b0;

            wait (ready === 1'b0);

            $display("KEY INIT started");

            wait (ready === 1'b1);

            $display("KEY INIT completed");

            init_end = $time;
            init_cycles = (init_end - init_start) / 10;

            @(negedge clk);
            next = 1'b1;

            $display("Sending NEXT...");

            @(posedge clk);
            enc_start = $time;

            @(negedge clk);
            next = 1'b0;

            $display("Waiting for result_valid...");

            wait (result_valid === 1'b0);
            wait (result_valid === 1'b1);

            enc_end = $time;
            enc_cycles = (enc_end - enc_start) / 10;

            $display("--------------------------------------");
            $display("AES-128 TEST %0d", test_id);
            $display("PT  = %032h", test_pt);
            $display("KEY = %032h", test_key);
            $display("CT  = %032h", result);
            $display("EXP = %032h", expected_ct);

            $display("KEY INIT CYCLES = %0d",
                     init_cycles);

            $display("ENCRYPT CYCLES  = %0d",
                     enc_cycles);

            $display("ENCRYPT TIME    = %0d ns",
                     enc_cycles * 10);

            if (result !== expected_ct) begin
                $display("RESULT: FAIL");
                $fatal(1, "AES ciphertext mismatch");
            end
            else begin
                $display("RESULT: PASS");
            end

            repeat (2) @(negedge clk);
        end
    endtask

    initial begin
        repeat (5) @(negedge clk);
        reset_n = 1'b1;

        $display("RESET released");

        run_test(
            1,
            128'h000102030405060708090A0B0C0D0E0F,
            128'h00112233445566778899AABBCCDDEEFF,
            128'h69C4E0D86A7B0430D8CDB78070B4C55A
        );

        run_test(
            2,
            128'h00000000000000000000000000000000,
            128'h00000000000000000000000000000000,
            128'h66E94BD4EF8A2C3B884CFA59CA342B2E
        );

        $display("--------------------------------------");
        $display("ALL AES TESTS PASSED");
        $finish;
    end

    initial begin
        #100000;

        $display("--------------------------------------");
        $display("TIMEOUT DEBUG");
        $display("TIME         = %0d ns", $time);
        $display("reset_n      = %b", reset_n);
        $display("init         = %b", init);
        $display("next         = %b", next);
        $display("ready        = %b", ready);
        $display("result_valid = %b", result_valid);
        $display("core_ready   = %b", dut.core.ready);
        $display("core_valid   = %b",
                 dut.core.result_valid);

        $fatal(1, "Simulation timeout");
    end

endmodule
