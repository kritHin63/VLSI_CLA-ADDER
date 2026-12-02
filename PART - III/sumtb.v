`timescale 1ns / 1ps

module tb_sum_block;
    reg [3:0] p, c;
    wire [3:0] sum;

    sum_block uut (.p(p), .c(c), .sum(sum));

    initial begin
        $dumpfile("sum_block.vcd");
        $dumpvars(0, tb_sum_block);
        $monitor("t=%0t | p=%b c=%b -> sum=%b", $time, p, c, sum);

        p = 4'b0000; c = 4'b0000;
        #10 p = 4'b1010; c = 4'b0000;
        #10 p = 4'b1010; c = 4'b1111;
        #10 p = 4'b1100; c = 4'b1010;
        #10 p = 4'b1111; c = 4'b1111;
        #10 $finish;
    end
endmodule