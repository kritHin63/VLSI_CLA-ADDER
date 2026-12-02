// FPGA test design for the 4-bit CLA (Boolean board, oscilloscope + LED validation)
//
//  SW[1:0]   test clock speed : 00 = 1 kHz, 01 = 100 kHz, 10 = 1 MHz, 11 = 10 MHz
//  SW[2]     1 = delay test (carry-in of the combinational adder toggles every test-clock period)
//  SW[15:12] operand A of the delay test (set 1111, the second operand is ~A = 0000)
//  BTN[0]    reset the sequencer
//
//  The registered CLA runs a fixed sequence of 16 vectors forever (the same ones as tb_cla4.v) and an
//  on-chip checker compares every result with a reference calculation.
//
//  Scope pins:
//   PA[0] sync (high while vector 0 is applied)  PA[1] test clock   PA[2] carry in applied   PA[3] cout
//   PA[6] pass                                   PA[7] fail
//   PB[3:0] sum[3:0] (registered)                PB[7:4] operand A applied
//   PC[3:0] operand B applied
//   PC[4] cin of the delay test   PC[5] cout (combinational)   PC[6] sum[3] (comb.)   PC[7] sum[0] (comb.)
//
//  LEDs: LED[3:0] sum, LED[4] cout, LED[11] test clock, LED[14] pass, LED[15] fail
module hw_cla4_scope_top #(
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
    wire       tick = (cnt == half - 1) && !tclk;
    always @(posedge clk100) begin
        if (rst) begin cnt <= 0; tclk <= 0; end
        else if (cnt >= half - 1) begin cnt <= 0; tclk <= ~tclk; end
        else cnt <= cnt + 1;
    end

    // ---------------------------------------------------------------- vector ROM : {a, b, cin}
    reg [3:0] idx = 0;
    reg [8:0] v;
    always @* begin
        case (idx)
            4'd0 : v = {4'd0 , 4'd0 , 1'b0};
            4'd1 : v = {4'd0 , 4'd0 , 1'b1};
            4'd2 : v = {4'd3 , 4'd5 , 1'b0};
            4'd3 : v = {4'd7 , 4'd8 , 1'b1};
            4'd4 : v = {4'd15, 4'd1 , 1'b0};   // generate at bit 0, ripples through 4 bits
            4'd5 : v = {4'd15, 4'd0 , 1'b1};   // propagate on all bits, carry in ripples (worst case)
            4'd6 : v = {4'd15, 4'd15, 1'b0};
            4'd7 : v = {4'd15, 4'd15, 1'b1};
            4'd8 : v = {4'd9 , 4'd4 , 1'b1};
            4'd9 : v = {4'd5 , 4'd10, 1'b0};
            4'd10: v = {4'd5 , 4'd10, 1'b1};
            4'd11: v = {4'd8 , 4'd8 , 1'b0};
            4'd12: v = {4'd1 , 4'd1 , 1'b0};
            4'd13: v = {4'd7 , 4'd1 , 1'b0};
            4'd14: v = {4'd6 , 4'd3 , 1'b1};
            default: v = {4'd0, 4'd0, 1'b0};   // 15
        endcase
    end
    wire [3:0] v_a   = v[8:5];
    wire [3:0] v_b   = v[4:1];
    wire       v_cin = v[0];

    // ---------------------------------------------------------------- the circuit under test
    wire [3:0] sum;
    wire       cout;
    cla4_regce dut (.clk(clk100), .en(tick), .a(v_a), .b(v_b), .cin(v_cin), .sum(sum), .cout(cout));

    // ---------------------------------------------------------------- reference model and checker
    reg [4:0] e1 = 0, e2 = 0;
    reg [1:0] valid = 0;
    reg       seq_done = 0, fail = 0;
    always @(posedge clk100) begin
        if (rst) begin
            idx <= 0; valid <= 0; seq_done <= 0; fail <= 0; e1 <= 0; e2 <= 0;
        end else if (tick) begin
            e1 <= v_a + v_b + v_cin;
            e2 <= e1;
            if (valid != 2'd2) valid <= valid + 1;
            if (valid == 2'd2 && {cout, sum} !== e2) fail <= 1;
            if (idx == 4'd15) begin idx <= 0; if (valid == 2'd2) seq_done <= 1; end
            else idx <= idx + 1;
        end
    end

    reg sync = 0;
    always @(posedge clk100) if (tick) sync <= (idx == 4'd15);

    // ---------------------------------------------------------------- delay test (combinational adder)
    reg [3:0] a_dt = 0, b_dt = 0;
    reg       cin_dt = 0;
    always @(posedge clk100) if (tick) begin
        a_dt   <= SW[15:12];
        b_dt   <= ~SW[15:12];
        cin_dt <= SW[2] ? ~cin_dt : 1'b0;
    end
    wire [3:0] sum_c;
    wire       cout_c;
    cla4 dut_c (.a(a_dt), .b(b_dt), .cin(cin_dt), .sum(sum_c), .cout(cout_c));

    // ---------------------------------------------------------------- outputs
    wire pass = seq_done & ~fail;
    assign PA = {fail, pass, 2'b00, cout, v_cin, tclk, sync};
    assign PB = {v_a, sum};
    assign PC = {sum_c[0], sum_c[3], cout_c, cin_dt, v_b};
    assign LED = {fail, pass, 2'b00, tclk, 6'b000000, cout, sum};
endmodule
