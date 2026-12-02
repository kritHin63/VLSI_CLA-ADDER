`timescale 1ns / 1ps

module tb_cla;
reg [3:0] a, b;
reg cin, clk;
wire [3:0] sum;
wire cout;

top_cla_registered UUT(a, b, cin, clk, sum, cout);

initial begin
    clk = 0;
    forever #5 clk = ~clk;
end

initial begin
    $dumpfile("cla_4bit.vcd");
    $dumpvars(0, tb_cla);
    $monitor("Time=%0t ns | clk=%b | In: a=%d b=%d cin=%b | Out (1 clk later): cout=%b sum=%d", 
              $time, clk, a, b, cin, cout, sum);

    a = 4'd0;  b = 4'd0;  cin = 1'b0;
    #12 a = 4'd3;  b = 4'd5;  cin = 1'b0; // 3 + 5 + 0 = 8  (cout=0, sum=8)
    #10 a = 4'd7;  b = 4'd8;  cin = 1'b1; // 7 + 8 + 1 = 16 (cout=1, sum=0)
    #10 a = 4'd15; b = 4'd1;  cin = 1'b0; // 15 + 1 + 0 = 16 (cout=1, sum=0)
    #10 a = 4'd9;  b = 4'd4;  cin = 1'b1; // 9 + 4 + 1 = 14 (cout=0, sum=14)
    #25 $finish;
end
endmodule