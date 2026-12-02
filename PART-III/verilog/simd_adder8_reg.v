// Registered version of the SIMD adder (input registers, adder, output registers).
// simd_mode is registered together with the operands, so a mode change always applies to the
// operands that were applied with it.
module simd_adder8_reg (
    input        clk,
    input  [7:0] a,
    input  [7:0] b,
    input        cin,
    input        simd_mode,
    output reg [7:0] sum,
    output reg       cout4,
    output reg       cout8
);
    reg  [7:0] a_q, b_q;
    reg        cin_q, mode_q;
    wire [7:0] s;
    wire       co4, co8;

    always @(posedge clk) begin
        a_q    <= a;
        b_q    <= b;
        cin_q  <= cin;
        mode_q <= simd_mode;
        sum    <= s;
        cout4  <= co4;
        cout8  <= co8;
    end

    simd_adder8 u_add (.a(a_q), .b(b_q), .cin(cin_q), .simd_mode(mode_q),
                       .sum(s), .cout4(co4), .cout8(co8));
endmodule
