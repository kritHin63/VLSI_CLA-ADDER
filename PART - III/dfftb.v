`timescale 1ns / 1ps

module tb_dff;
    reg clk, d_1;
    reg [3:0] d_4;
    wire q_1;
    wire [3:0] q_4;

    dff_1bit u1 (.d(d_1), .clk(clk), .q(q_1));
    dff_4bit u2 (.d(d_4), .clk(clk), .q(q_4));

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        $dumpfile("dff.vcd");
        $dumpvars(0, tb_dff);
        $monitor("t=%0t clk=%b | d1=%b q1=%b | d4=%b q4=%b", $time, clk, d_1, q_1, d_4, q_4);
        d_1 = 0; d_4 = 4'b0000;
        #12 d_1 = 1; d_4 = 4'b1010;
        #10 d_1 = 0; d_4 = 4'b0101;
        #10 d_1 = 1; d_4 = 4'b1111;
        #10 $finish;
    end
endmodule