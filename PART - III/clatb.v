`timescale 1ns / 1ps

module tb_cla_block;
    reg [3:0] p, g;
    reg cin;
    wire [3:0] c;
    wire cout;

    cla_block uut (.p(p), .g(g), .cin(cin), .c(c), .cout(cout));

    initial begin
        $dumpfile("cla_block.vcd");
        $dumpvars(0, tb_cla_block);
        $monitor("t=%0t | p=%b g=%b cin=%b -> c=%b cout=%b", $time, p, g, cin, c, cout);

        p = 4'b0000; g = 4'b0000; cin = 0; // All zeros
        #10 p = 4'b1111; g = 4'b0000; cin = 1; // Full carry propagation
        #10 p = 4'b0000; g = 4'b1010; cin = 0; // Carry generation at bits 1 & 3
        #10 p = 4'b0110; g = 4'b0001; cin = 0; // Generate at bit 0, propagate through 1 & 2
        #10 p = 4'b1010; g = 4'b0101; cin = 1; // Mixed generate & propagate
        #10 $finish;
    end
endmodule