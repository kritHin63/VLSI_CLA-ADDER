// 8-bit SIMD-reconfigurable adder built from two 4-bit CLA modules (combinational)
//   simd_mode = 0 : 8-bit mode,   cout4 of CLA0 propagates into cin of CLA1
//   simd_mode = 1 : dual 4-bit mode, the inter-block carry is forced to 0
// carry-gating cell:  cin1 = cout4 & ~simd_mode
module simd_adder8 (
    input  [7:0] a,
    input  [7:0] b,
    input        cin,          // carry in of the lower block
    input        simd_mode,
    output [7:0] sum,
    output       cout4,        // carry out of CLA0 (bits 3:0)
    output       cout8         // carry out of CLA1 (bits 7:4)
);
    wire cin1 = cout4 & ~simd_mode;

    cla4 u_cla0 (.a(a[3:0]), .b(b[3:0]), .cin(cin),  .sum(sum[3:0]), .cout(cout4));
    cla4 u_cla1 (.a(a[7:4]), .b(b[7:4]), .cin(cin1), .sum(sum[7:4]), .cout(cout8));
endmodule
