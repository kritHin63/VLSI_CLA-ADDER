// Directed, self-checking test of the registered 4-bit CLA (use this one for the waveform)
`timescale 1ns/1ps
module tb_cla4;
    reg        clk = 0;
    reg  [3:0] a = 0, b = 0;
    reg        cin = 0;
    wire [3:0] sum;
    wire       cout;
    integer    errors = 0, n = 0;
    reg  [4:0] expected;

    cla4_reg dut (.clk(clk), .a(a), .b(b), .cin(cin), .sum(sum), .cout(cout));

    always #5 clk = ~clk;                       // 100 MHz clock

    // apply one vector, wait for the two clock edges (input register, output register), check
    task apply(input [3:0] ta, input [3:0] tb_, input tc, input [8*56-1:0] name);
        begin
            @(negedge clk);
            a = ta; b = tb_; cin = tc;
            @(posedge clk);                     // operands captured
            @(posedge clk); #1;                 // result captured
            expected = ta + tb_ + tc;
            n = n + 1;
            if ({cout, sum} !== expected) begin
                errors = errors + 1;
                $display("FAIL %0s: %0d + %0d + %0d -> cout=%b sum=%0d, expected %0d", name, ta, tb_, tc, cout, sum, expected);
            end else
                $display("PASS %0s: %0d + %0d + %0d = %0d (cout=%b, sum=%b)", name, ta, tb_, tc, expected, cout, sum);
        end
    endtask

    initial begin
        $display("---- 4-bit CLA directed test ----");
        apply(4'd0 , 4'd0 , 0, "zero            ");
        apply(4'd0 , 4'd0 , 1, "cin only        ");
        apply(4'd3 , 4'd5 , 0, "no carry         ");
        apply(4'd7 , 4'd8 , 1, "all propagate+cin");
        apply(4'd15, 4'd1 , 0, "generate bit0, ripple through 4 bits (worst)");
        apply(4'd15, 4'd0 , 1, "propagate all, cin ripples (worst case)");
        apply(4'd15, 4'd15, 0, "max + max        ");
        apply(4'd15, 4'd15, 1, "max + max + cin  ");
        apply(4'd9 , 4'd4 , 1, "mixed            ");
        apply(4'd5 , 4'd10, 0, "p=1111, no carry ");
        apply(4'd5 , 4'd10, 1, "p=1111, cin=1    ");
        apply(4'd8 , 4'd8 , 0, "generate at MSB  ");
        apply(4'd1 , 4'd1 , 0, "generate at bit0, kill above");
        apply(4'd7 , 4'd1 , 0, "ripple through 3 bits");
        apply(4'd6 , 4'd3 , 1, "mixed            ");
        apply(4'd0 , 4'd0 , 0, "back to zero     ");
        $display("---- %0d vectors, %0d errors ----", n, errors);
        if (errors == 0) $display("ALL TESTS PASSED"); else $display("TESTS FAILED");
        #20 $finish;
    end
endmodule
