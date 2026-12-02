`timescale 1ns / 1ps

module sum_block(p, c, sum);
input [3:0] p, c;
output reg [3:0] sum;

always @(*) begin
    sum = p ^ c; // Sum: Si = Pi XOR Ci
end
endmodule