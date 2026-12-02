// Exhaustive test of the combinational 4-bit CLA: all 16 x 16 x 2 = 512 input combinations
`timescale 1ns/1ps
module tb_cla4_exh;
    reg  [3:0] a, b;
    reg        cin;
    wire [3:0] sum;
    wire       cout;
    integer    i, j, k, errors = 0;
    cla4 dut (.a(a), .b(b), .cin(cin), .sum(sum), .cout(cout));

    initial begin
        for (i = 0; i < 16; i = i + 1)
            for (j = 0; j < 16; j = j + 1)
                for (k = 0; k < 2; k = k + 1) begin
                    a = i; b = j; cin = k; #1;
                    if ({cout, sum} !== i + j + k) begin
                        errors = errors + 1;
                        $display("FAIL: %0d + %0d + %0d -> %0d", i, j, k, {cout, sum});
                    end
                end
        $display("---- 512 combinations, %0d errors ----", errors);
        if (errors == 0) $display("ALL TESTS PASSED"); else $display("TESTS FAILED");
        $finish;
    end
endmodule
