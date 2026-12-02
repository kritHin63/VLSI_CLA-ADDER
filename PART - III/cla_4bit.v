`timescale 1ns / 1ps

module cla_4bit(a, b, cin, sum, cout);
input [3:0] a, b;
input cin;
output [3:0] sum;
output cout;
wire [3:0] p, g, c;

pg_block  U1(a, b, p, g);
cla_block U2(p, g, cin, c, cout);
sum_block U3(p, c, sum);
endmodule