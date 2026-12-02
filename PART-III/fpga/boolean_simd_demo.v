// Demo top for the Real Digital Boolean board (combinational, no clock needed)
//   SW[7:0]   = A            SW[15:8] = B
//   BTN[0]    = SIMD_MODE    (0 = 8-bit adder, 1 = two independent 4-bit adders)
//   BTN[1]    = carry in of the low nibble
//   LED[7:0]  = sum          LED[8] = carry out of the low nibble (cout4)   LED[9] = cout8
module boolean_simd_demo (
    input  [15:0] SW,
    input  [1:0]  BTN,
    output [15:0] LED
);
    wire [7:0] sum;
    wire       cout4, cout8;

    simd_adder8 u_add (.a(SW[7:0]), .b(SW[15:8]), .cin(BTN[1]), .simd_mode(BTN[0]),
                       .sum(sum), .cout4(cout4), .cout8(cout8));

    assign LED = {6'b000000, cout8, cout4, sum};
endmodule
