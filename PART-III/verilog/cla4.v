// 4-bit Carry Look-Ahead adder, behavioural description (combinational)
//   p_i = a_i ^ b_i     (propagate)
//   g_i = a_i & b_i     (generate)
//   c_{i+1} = g_i | p_i & c_i, written out in look-ahead form so that every carry
//   depends only on p, g and cin (no ripple through the previous carries)
module cla4 (
    input  [3:0] a,
    input  [3:0] b,
    input        cin,
    output [3:0] sum,
    output       cout
);
    wire [3:0] p = a ^ b;
    wire [3:0] g = a & b;
    wire [4:0] c;

    assign c[0] = cin;
    assign c[1] = g[0] | (p[0] & cin);
    assign c[2] = g[1] | (p[1] & g[0]) | (p[1] & p[0] & cin);
    assign c[3] = g[2] | (p[2] & g[1]) | (p[2] & p[1] & g[0])
                | (p[2] & p[1] & p[0] & cin);
    assign c[4] = g[3] | (p[3] & g[2]) | (p[3] & p[2] & g[1])
                | (p[3] & p[2] & p[1] & g[0]) | (p[3] & p[2] & p[1] & p[0] & cin);

    assign sum  = p ^ c[3:0];     // s_i = p_i xor c_i
    assign cout = c[4];
endmodule
