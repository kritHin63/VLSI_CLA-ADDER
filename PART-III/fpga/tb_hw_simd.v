// Simulation of the FPGA test design with a fast test clock (every 4th clk100 cycle)
`timescale 1ns/1ps
module tb_hw_simd;
    reg clk100 = 0;
    reg [15:0] SW = 0;
    reg [3:0] BTN = 0;
    wire [15:0] LED;
    wire [7:0] PA, PB, PC;
    integer i;
    reg okm0, okm1;
    hw_simd_scope_top #(.H00(2), .H01(2), .H10(2), .H11(2)) dut (.clk100(clk100), .SW(SW), .BTN(BTN), .LED(LED), .PA(PA), .PB(PB), .PC(PC));
    always #5 clk100 = ~clk100;
    initial begin
        BTN[0] = 1; #50; BTN[0] = 0;
        // run the sequence a few times
        #(10 * 4 * 21 * 4);
        $display("sequencer: pass=%b fail=%b", LED[14], LED[15]);
        if (LED[14] && !LED[15]) $display("HW SEQUENCER TEST PASSED"); else $display("HW SEQUENCER TEST FAILED");
        // delay test: A=FF, B=00, cin toggles
        SW[15:8] = 8'hFF; SW[2] = 1; SW[3] = 0;
        #(10 * 4 * 8);
        okm0 = 1; okm1 = 1;
        for (i = 0; i < 8; i = i + 1) begin
            #(10 * 4);
            $display("delay test mode 0: cin=%b cout8=%b sum7=%b", PC[0], PC[1], PC[2]);
            if (!(PC[0] === PC[1] && PC[0] !== PC[2])) okm0 = 0;
        end
        if (okm0) $display("DELAY TEST MODE 0 OK"); else $display("DELAY TEST MODE 0 FAILED");
        SW[3] = 1;
        for (i = 0; i < 8; i = i + 1) begin
            #(10 * 4);
            $display("delay test mode 1: cin=%b cout8=%b cout4=%b sum7=%b sum3=%b", PC[0], PC[1], PC[3], PC[2], PC[4]);
            if (!(PC[1] === 1'b0 && PC[2] === 1'b1 && PC[3] === PC[0] && PC[4] !== PC[0])) okm1 = 0;
        end
        if (okm1) $display("DELAY TEST MODE 1 OK"); else $display("DELAY TEST MODE 1 FAILED");
        $finish;
    end
endmodule
