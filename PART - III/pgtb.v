`timescale 1ns / 1ps

module tb_pg_block;
    reg [3:0] a, b;
    wire [3:0] p, g;

    pg_block uut (.a(a), .b(b), .p(p), .g(g));

    initial begin
        $dumpfile("pg_block.vcd");
        $dumpvars(0, tb_pg_block);
        $monitor("t=%0t | a=%b b=%b -> p=%b g=%b", $time, a, b, p, g);

        a = 4'b0000; b = 4'b0000;
        #10 a = 4'b1010; b = 4'b0101;
        #10 a = 4'b1100; b = 4'b1010;
        #10 a = 4'b1111; b = 4'b0000;
        #10 a = 4'b1111; b = 4'b1111;
        #10 $finish;
    end
endmodule