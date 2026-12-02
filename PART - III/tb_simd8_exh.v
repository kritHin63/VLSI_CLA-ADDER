// Exhaustive test of the combinational SIMD adder: every a, b, cin in both modes (262,144 combinations)
`timescale 1ns/1ps
module tb_simd8_exh;
    reg  [7:0] a, b; reg cin, mode;
    wire [7:0] sum; wire cout4, cout8;
    integer i, errors = 0;
    reg [8:0] e8; reg [4:0] elo, ehi;
    simd_adder8 dut (.a(a), .b(b), .cin(cin), .simd_mode(mode), .sum(sum), .cout4(cout4), .cout8(cout8));
    initial begin
        for (i = 0; i < 262144; i = i + 1) begin
            {mode, a, b, cin} = i[17:0];
            #1;
            elo = a[3:0] + b[3:0] + cin;
            if (mode == 0) begin
                e8 = a + b + cin;
                if ({cout8, sum} !== e8 || cout4 !== elo[4]) errors = errors + 1;
            end else begin
                ehi = a[7:4] + b[7:4];
                if ({cout4, sum[3:0]} !== elo || {cout8, sum[7:4]} !== ehi) errors = errors + 1;
            end
        end
        $display("%0d combinations, %0d errors", 262144, errors);
        if (errors == 0) $display("ALL TESTS PASSED"); else $display("TESTS FAILED");
        $finish;
    end
endmodule
