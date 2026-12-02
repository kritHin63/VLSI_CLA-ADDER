`timescale 1ns / 1ps

module pg_block(a, b, p, g);
input [3:0] a, b;
output reg [3:0] p, g;

always @(*) begin
    p = a ^ b;   // Propagate: Pi = Ai XOR Bi
    g = a & b;   // Generate : Gi = Ai AND Bi
end
endmodule
