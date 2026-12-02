// Directed, self-checking test of the registered 8-bit SIMD adder (use this one for the waveform)
//   mode 0: {cout8, sum[7:0]} = a + b + cin
//   mode 1: {cout4, sum[3:0]} = a[3:0] + b[3:0] + cin     and    {cout8, sum[7:4]} = a[7:4] + b[7:4]
`timescale 1ns/1ps
module tb_simd8;
    reg        clk = 0;
    reg  [7:0] a = 0, b = 0;
    reg        cin = 0, mode = 0;
    wire [7:0] sum;
    wire       cout4, cout8;
    integer    errors = 0, n = 0;
    reg  [8:0] e8;
    reg  [4:0] elo, ehi;
    reg        ok;

    simd_adder8_reg dut (.clk(clk), .a(a), .b(b), .cin(cin), .simd_mode(mode),
                         .sum(sum), .cout4(cout4), .cout8(cout8));

    always #5 clk = ~clk;                       // 100 MHz clock

    task apply(input m, input [7:0] ta, input [7:0] tb_, input tc, input [8*56-1:0] name);
        begin
            @(negedge clk);
            mode = m; a = ta; b = tb_; cin = tc;
            @(posedge clk);                     // operands and mode captured
            @(posedge clk); #1;                 // result captured
            n  = n + 1;
            e8  = ta + tb_ + tc;                // 8-bit mode result
            elo = ta[3:0] + tb_[3:0] + tc;      // dual mode, low nibble (cin of the low block)
            ehi = ta[7:4] + tb_[7:4];           // dual mode, high nibble (carry forced to 0)
            if (m == 0) ok = ({cout8, sum} === e8) && (cout4 === ({1'b0, ta[3:0]} + tb_[3:0] + tc) >> 4);
            else        ok = ({cout4, sum[3:0]} === elo) && ({cout8, sum[7:4]} === ehi);
            if (!ok) begin
                errors = errors + 1;
                $display("FAIL %0s mode=%b a=%h b=%h cin=%b -> cout8=%b sum=%h cout4=%b", name, m, ta, tb_, tc, cout8, sum, cout4);
            end else if (m == 0)
                $display("PASS %0s mode=0 %h + %h + %b = %0d (cout8=%b sum=%h)", name, ta, tb_, tc, e8, cout8, sum);
            else
                $display("PASS %0s mode=1 low: %h+%h+%b = %0d, high: %h+%h = %0d (cout4=%b cout8=%b sum=%h)", name, ta[3:0], tb_[3:0], tc, elo, ta[7:4], tb_[7:4], ehi, cout4, cout8, sum);
        end
    endtask

    initial begin
        $display("---- 8-bit SIMD adder directed test ----");
        // ---------------- mode 0 : one 8-bit adder
        apply(0, 8'h00, 8'h00, 0, "M0 zero                         ");
        apply(0, 8'hFF, 8'h00, 1, "M0 worst case, cin ripples 8 bit ");
        apply(0, 8'hFF, 8'h01, 0, "M0 generate at bit0, ripple      ");
        apply(0, 8'h0F, 8'h01, 0, "M0 carry crosses the nibble     ");
        apply(0, 8'h7F, 8'h01, 0, "M0 carry into bit 7             ");
        apply(0, 8'hA5, 8'h5A, 0, "M0 p=FF, no carry               ");
        apply(0, 8'hA5, 8'h5A, 1, "M0 p=FF, cin ripples            ");
        apply(0, 8'h80, 8'h80, 0, "M0 generate at MSB              ");
        apply(0, 8'hFF, 8'hFF, 1, "M0 max + max + cin              ");
        apply(0, 8'h3C, 8'hC4, 0, "M0 mixed                        ");
        // ---------------- mode 1 : two independent 4-bit adders
        apply(1, 8'h0F, 8'h01, 0, "M1 low nibble carries, must NOT enter high nibble");
        apply(1, 8'hFF, 8'h00, 1, "M1 cin ripples through low nibble only");
        apply(1, 8'hFF, 8'h01, 0, "M1 low carry blocked, high = F+0");
        apply(1, 8'hFF, 8'hFF, 1, "M1 both nibbles overflow        ");
        apply(1, 8'h8F, 8'h71, 0, "M1 mixed                        ");
        apply(1, 8'h55, 8'hAA, 0, "M1 p=F in both nibbles          ");
        apply(1, 8'hF0, 8'h10, 0, "M1 only high nibble carries     ");
        apply(1, 8'h00, 8'h00, 0, "M1 zero                         ");
        // ---------------- mode change with the same operands
        apply(0, 8'h0F, 8'h01, 0, "M0 same operands as next line   ");
        apply(1, 8'h0F, 8'h01, 0, "M1 same operands: carry now gated");
        apply(0, 8'h00, 8'h00, 0, "M0 back to zero                 ");
        $display("---- %0d vectors, %0d errors ----", n, errors);
        if (errors == 0) $display("ALL TESTS PASSED"); else $display("TESTS FAILED");
        #20 $finish;
    end
endmodule
