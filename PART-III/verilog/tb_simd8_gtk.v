// Directed, self-checking testbench of the registered 8-bit SIMD adder, with VCD dump for GTKWave
//   mode 0 (SIMD_MODE=0): {cout8, sum[7:0]} = a + b + cin                      (one 8-bit adder)
//   mode 1 (SIMD_MODE=1): {cout4, sum[3:0]} = a[3:0] + b[3:0] + cin            (two independent 4-bit adders)
//                         {cout8, sum[7:4]} = a[7:4] + b[7:4]
// Vector k is applied at t = 10 + 20(k-1) ns (falling clock edge), captured by the input registers at the next
// rising edge and by the output registers at the one after, so its result is visible from t = 25 + 20(k-1) ns.
`timescale 1ns/1ps
module tb_simd8_gtk;
    reg        clk = 0;
    reg  [7:0] a = 0, b = 0;
    reg        cin = 0, mode = 0;
    wire [7:0] sum;
    wire       cout4, cout8;

    // signals only for the waveform window
    reg  [4:0]        vec_no = 0;              // number of the vector being applied (1..21)
    reg  [8*48-1:0]   test_name = 0;           // description, show it in GTKWave with  Data Format -> ASCII
    reg  [7:0]        exp_sum = 0;             // expected result
    reg               exp_cout4 = 0, exp_cout8 = 0;
    reg               check_ok = 1;            // 1 = result of the last vector is correct

    integer errors = 0, n = 0;
    reg [8:0] e8;
    reg [4:0] elo, ehi;

    simd_adder8_reg dut (.clk(clk), .a(a), .b(b), .cin(cin), .simd_mode(mode),
                         .sum(sum), .cout4(cout4), .cout8(cout8));

    always #5 clk = ~clk;                      // 100 MHz

    task apply(input m, input [7:0] ta, input [7:0] tb_, input tc, input [8*48-1:0] name);
        begin
            @(negedge clk);
            mode = m; a = ta; b = tb_; cin = tc;
            vec_no = vec_no + 1; test_name = name;
            // expected result
            e8  = ta + tb_ + tc;
            elo = ta[3:0] + tb_[3:0] + tc;
            ehi = ta[7:4] + tb_[7:4];
            if (m == 0) begin exp_sum = e8[7:0];               exp_cout8 = e8[8];
                              exp_cout4 = (({1'b0, ta[3:0]} + tb_[3:0] + tc) >> 4) & 1'b1; end
            else        begin exp_sum = {ehi[3:0], elo[3:0]};  exp_cout8 = ehi[4];  exp_cout4 = elo[4]; end
            @(posedge clk);                    // operands and mode captured
            @(posedge clk); #1;                // result captured
            n = n + 1;
            check_ok = ({exp_cout8, exp_cout4, exp_sum} === {cout8, cout4, sum});
            if (!check_ok) begin
                errors = errors + 1;
                $display("FAIL #%0d %0s  mode=%b a=%h b=%h cin=%b -> cout8=%b cout4=%b sum=%h (expected %b %b %h)",
                         n, name, m, ta, tb_, tc, cout8, cout4, sum, exp_cout8, exp_cout4, exp_sum);
            end else
                $display("PASS #%0d %0s  mode=%b a=%h b=%h cin=%b -> cout8=%b cout4=%b sum=%h",
                         n, name, m, ta, tb_, tc, cout8, cout4, sum);
        end
    endtask

    initial begin
        $dumpfile("simd8.vcd");
        $dumpvars(0, tb_simd8_gtk);
        $display("---- 8-bit SIMD adder directed test ----");
        // ------------------------------------ mode 0 : one 8-bit adder
        apply(0, 8'h00, 8'h00, 0, "M0 zero");
        apply(0, 8'hFF, 8'h00, 1, "M0 worst case: cin ripples through 8 bits");
        apply(0, 8'hFF, 8'h01, 0, "M0 generate at bit 0, carried through 8 bits");
        apply(0, 8'h0F, 8'h01, 0, "M0 carry crosses the nibble boundary");
        apply(0, 8'h7F, 8'h01, 0, "M0 carry into bit 7");
        apply(0, 8'hA5, 8'h5A, 0, "M0 P=FF, no carry source");
        apply(0, 8'hA5, 8'h5A, 1, "M0 P=FF, cin ripples through 8 bits");
        apply(0, 8'h80, 8'h80, 0, "M0 generate at the MSB only");
        apply(0, 8'hFF, 8'hFF, 1, "M0 max + max + cin");
        apply(0, 8'h3C, 8'hC4, 0, "M0 mixed, carry from low into high nibble");
        // ------------------------------------ mode 1 : two independent 4-bit adders
        apply(1, 8'h0F, 8'h01, 0, "M1 low carry must NOT enter the high nibble");
        apply(1, 8'hFF, 8'h00, 1, "M1 cin ripples through the low nibble only");
        apply(1, 8'hFF, 8'h01, 0, "M1 low carry blocked, high = F+0");
        apply(1, 8'hFF, 8'hFF, 1, "M1 both nibbles overflow independently");
        apply(1, 8'h8F, 8'h71, 0, "M1 low carry blocked, high = 8+7");
        apply(1, 8'h55, 8'hAA, 0, "M1 P=F in both nibbles, no carry");
        apply(1, 8'hF0, 8'h10, 0, "M1 only the high nibble carries");
        apply(1, 8'h00, 8'h00, 0, "M1 zero");
        // ------------------------------------ same operands, mode switched
        apply(0, 8'h0F, 8'h01, 0, "M0 same operands (mode 0)");
        apply(1, 8'h0F, 8'h01, 0, "M1 same operands (mode 1): carry now gated");
        apply(0, 8'h00, 8'h00, 0, "M0 back to zero");
        $display("---- %0d vectors, %0d errors ----", n, errors);
        if (errors == 0) $display("ALL TESTS PASSED"); else $display("TESTS FAILED");
        #20 $finish;
    end
endmodule
