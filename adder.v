`timescale 1ns / 1ps
// Simple 32-bit adder (PC+4 and branch target)
module adder (
    input  [31:0] a,
    input  [31:0] b,
    output [31:0] y
);
    assign y = a + b;
endmodule
