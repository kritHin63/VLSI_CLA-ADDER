`timescale 1ns / 1ps

module dff_1bit(d, clk, q);
input d, clk;
output reg q;

always @(posedge clk) begin
    q <= d;
end
endmodule

module dff_4bit(d, clk, q);
input [3:0] d;
input clk;
output reg [3:0] q;

always @(posedge clk) begin
    q <= d;
end
endmodule