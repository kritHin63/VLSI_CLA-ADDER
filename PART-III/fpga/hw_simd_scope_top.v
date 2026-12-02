// FPGA test design for the 8-bit SIMD adder (Boolean board, oscilloscope + LED validation)
//
//  SW[1:0]  test clock speed : 00 = 1 kHz, 01 = 100 kHz, 10 = 1 MHz, 11 = 10 MHz
//  SW[2]    1 = delay test (carry-in of the combinational adder toggles every test-clock period)
//  SW[3]    SIMD_MODE used in the delay test
//  SW[15:8] operand A of the delay test (set FF, the second operand is ~A = 00)
//  BTN[0]   reset the sequencer
//
//  The registered adder runs a fixed sequence of 21 vectors forever (the same ones as tb_simd8.v) and an
//  on-chip checker compares every result with a reference calculation.
//
//  Scope pins:
//   PA[0] sync (high while vector 0 is applied)   PA[1] test clock         PA[2] SIMD_MODE applied   PA[3] carry in applied
//   PA[4] cout4                                   PA[5] cout8              PA[6] pass                PA[7] fail
//   PB[7:0] sum[7:0] (registered)
//   PC[0] cin of the delay test   PC[1] cout8 (combinational)  PC[2] sum[7] (comb.)  PC[3] cout4 (comb.)  PC[4] sum[3] (comb.)
//
//  LEDs: LED[7:0] sum, LED[8] cout4, LED[9] cout8, LED[10] mode, LED[11] test clock, LED[14] pass, LED[15] fail
module hw_simd_scope_top #(
    parameter H00 = 50000,   // half period of the test clock in 100 MHz cycles: 1 kHz
    parameter H01 = 500,     //                                                  100 kHz
    parameter H10 = 50,      //                                                  1 MHz
    parameter H11 = 5        //                                                  10 MHz
)(
    input         clk100,
    input  [15:0] SW,
    input  [3:0]  BTN,
    output [15:0] LED,
    output [7:0]  PA,
    output [7:0]  PB,
    output [7:0]  PC
);
    wire rst = BTN[0];

    // ---------------------------------------------------------------- test clock (enable) generator
    wire [16:0] half = (SW[1:0] == 2'b00) ? H00 : (SW[1:0] == 2'b01) ? H01 :
                       (SW[1:0] == 2'b10) ? H10 : H11;
    reg [16:0] cnt  = 0;
    reg        tclk = 0;
    wire       tick = (cnt == half - 1) && !tclk;      // the clk100 edge on which tclk rises
    always @(posedge clk100) begin
        if (rst) begin cnt <= 0; tclk <= 0; end
        else if (cnt >= half - 1) begin cnt <= 0; tclk <= ~tclk; end
        else cnt <= cnt + 1;
    end

    // ---------------------------------------------------------------- vector ROM : {mode, a, b, cin}
    reg [4:0] idx = 0;
    reg [17:0] v;
    always @* begin
        case (idx)
            5'd0 : v = {1'b0, 8'h00, 8'h00, 1'b0};
            5'd1 : v = {1'b0, 8'hFF, 8'h00, 1'b1};   // worst case, cin ripples through 8 bits
            5'd2 : v = {1'b0, 8'hFF, 8'h01, 1'b0};
            5'd3 : v = {1'b0, 8'h0F, 8'h01, 1'b0};   // carry crosses the nibble
            5'd4 : v = {1'b0, 8'h7F, 8'h01, 1'b0};
            5'd5 : v = {1'b0, 8'hA5, 8'h5A, 1'b0};
            5'd6 : v = {1'b0, 8'hA5, 8'h5A, 1'b1};
            5'd7 : v = {1'b0, 8'h80, 8'h80, 1'b0};
            5'd8 : v = {1'b0, 8'hFF, 8'hFF, 1'b1};
            5'd9 : v = {1'b0, 8'h3C, 8'hC4, 1'b0};
            5'd10: v = {1'b1, 8'h0F, 8'h01, 1'b0};   // dual mode: low carry must not enter the high nibble
            5'd11: v = {1'b1, 8'hFF, 8'h00, 1'b1};
            5'd12: v = {1'b1, 8'hFF, 8'h01, 1'b0};
            5'd13: v = {1'b1, 8'hFF, 8'hFF, 1'b1};
            5'd14: v = {1'b1, 8'h8F, 8'h71, 1'b0};
            5'd15: v = {1'b1, 8'h55, 8'hAA, 1'b0};
            5'd16: v = {1'b1, 8'hF0, 8'h10, 1'b0};
            5'd17: v = {1'b1, 8'h00, 8'h00, 1'b0};
            5'd18: v = {1'b0, 8'h0F, 8'h01, 1'b0};   // same operands, mode 0
            5'd19: v = {1'b1, 8'h0F, 8'h01, 1'b0};   // same operands, mode 1
            default: v = {1'b0, 8'h00, 8'h00, 1'b0}; // 20
        endcase
    end
    wire        v_mode = v[17];
    wire [7:0]  v_a    = v[16:9];
    wire [7:0]  v_b    = v[8:1];
    wire        v_cin  = v[0];

    // ---------------------------------------------------------------- the circuit under test
    wire [7:0] sum;
    wire       cout4, cout8;
    simd_adder8_regce dut (.clk(clk100), .en(tick), .a(v_a), .b(v_b), .cin(v_cin), .simd_mode(v_mode),
                           .sum(sum), .cout4(cout4), .cout8(cout8));

    // ---------------------------------------------------------------- reference model and checker
    function [9:0] ref(input m, input [7:0] a, input [7:0] b, input c);   // {cout8, cout4, sum}
        reg [4:0] lo, hi;
        begin
            lo = a[3:0] + b[3:0] + c;
            hi = a[7:4] + b[7:4] + (m ? 1'b0 : lo[4]);
            ref = {hi[4], lo[4], hi[3:0], lo[3:0]};
        end
    endfunction

    reg [9:0] e1 = 0, e2 = 0;
    reg [1:0] valid = 0;
    reg       seq_done = 0, fail = 0;
    always @(posedge clk100) begin
        if (rst) begin
            idx <= 0; valid <= 0; seq_done <= 0; fail <= 0; e1 <= 0; e2 <= 0;
        end else if (tick) begin
            e1 <= ref(v_mode, v_a, v_b, v_cin);
            e2 <= e1;
            if (valid != 2'd2) valid <= valid + 1;
            if (valid == 2'd2 && {cout8, cout4, sum} !== e2) fail <= 1;
            if (idx == 5'd20) begin idx <= 0; if (valid == 2'd2) seq_done <= 1; end
            else idx <= idx + 1;
        end
    end

    reg sync = 0;
    always @(posedge clk100) if (tick) sync <= (idx == 5'd20);   // high while vector 0 is applied

    // ---------------------------------------------------------------- delay test (combinational adder)
    reg [7:0] a_dt = 0, b_dt = 0;
    reg       cin_dt = 0;
    always @(posedge clk100) if (tick) begin
        a_dt   <= SW[15:8];
        b_dt   <= ~SW[15:8];                 // B = ~A: with SW[15:8] = FF this is A = FF, B = 00
        cin_dt <= SW[2] ? ~cin_dt : 1'b0;
    end
    wire [7:0] sum_c;
    wire       cout4_c, cout8_c;
    simd_adder8 dut_c (.a(a_dt), .b(b_dt), .cin(cin_dt), .simd_mode(SW[3]), .sum(sum_c), .cout4(cout4_c), .cout8(cout8_c));

    // ---------------------------------------------------------------- outputs
    wire pass = seq_done & ~fail;
    assign PA = {fail, pass, cout8, cout4, v_cin, v_mode, tclk, sync};
    assign PB = sum;
    assign PC = {3'b000, sum_c[3], cout4_c, sum_c[7], cout8_c, cin_dt};
    assign LED = {fail, pass, 2'b00, tclk, v_mode, cout8, cout4, sum};
endmodule
