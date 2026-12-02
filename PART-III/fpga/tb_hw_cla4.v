// Simulation of the 4-bit CLA FPGA test design with a fast test clock
`timescale 1ns/1ps
module tb_hw_cla4;
    reg clk100 = 0;
    reg [15:0] SW = 0;
    reg [3:0] BTN = 0;
    wire [15:0] LED;
    wire [7:0] PA, PB, PC;
    integer i;
    reg okd;
    hw_cla4_scope_top #(.H00(2), .H01(2), .H10(2), .H11(2)) dut (.clk100(clk100), .SW(SW), .BTN(BTN), .LED(LED), .PA(PA), .PB(PB), .PC(PC));
    always #5 clk100 = ~clk100;
    initial begin
        BTN[0] = 1; #50; BTN[0] = 0;
        #(10 * 4 * 16 * 4);
        $display("sequencer: pass=%b fail=%b", LED[14], LED[15]);
        if (LED[14] && !LED[15]) $display("HW SEQUENCER TEST PASSED"); else $display("HW SEQUENCER TEST FAILED");
        SW[15:12] = 4'hF; SW[2] = 1; okd = 1;
        for (i = 0; i < 8; i = i + 1) begin
            #(10 * 4);
            $display("delay test: cin=%b cout=%b sum3=%b sum0=%b", PC[4], PC[5], PC[6], PC[7]);
            if (!(PC[4] === PC[5] && PC[4] !== PC[6] && PC[4] !== PC[7])) okd = 0;
        end
        if (okd) $display("DELAY TEST OK"); else $display("DELAY TEST FAILED");
        $finish;
    end
endmodule
