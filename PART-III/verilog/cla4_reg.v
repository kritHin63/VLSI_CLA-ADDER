// Registered 4-bit CLA (the circuit of the project figure): operands are captured by input
// registers on one rising clock edge, added, and the result is captured by output registers on
// the next rising edge. The sum therefore appears two edges after the operands were applied.
module cla4_reg (
    input        clk,
    input  [3:0] a,
    input  [3:0] b,
    input        cin,
    output reg [3:0] sum,
    output reg       cout
);
    reg  [3:0] a_q, b_q;
    reg        cin_q;
    wire [3:0] s;
    wire       co;

    always @(posedge clk) begin
        a_q   <= a;
        b_q   <= b;
        cin_q <= cin;
        sum   <= s;
        cout  <= co;
    end

    cla4 u_cla (.a(a_q), .b(b_q), .cin(cin_q), .sum(s), .cout(co));
endmodule
