`timescale 1ns / 1ps

module top_cla_registered(a, b, cin, clk, sum, cout);
input [3:0] a, b;
input cin, clk;
output [3:0] sum;
output cout;

wire [3:0] a_reg, b_reg, sum_comb;
wire cin_reg, cout_comb;

// Input D-FF registers (captures inputs on 1st posedge clk)
dff_4bit DFF_A(a, clk, a_reg);
dff_4bit DFF_B(b, clk, b_reg);
dff_1bit DFF_CIN(cin, clk, cin_reg);

// 4-bit Carry Look-Ahead Adder Core
cla_4bit CLA_CORE(a_reg, b_reg, cin_reg, sum_comb, cout_comb);

// Output D-FF registers (outputs appear on next posedge clk)
dff_4bit DFF_SUM(sum_comb, clk, sum);
dff_1bit DFF_COUT(cout_comb, clk, cout);
endmodule