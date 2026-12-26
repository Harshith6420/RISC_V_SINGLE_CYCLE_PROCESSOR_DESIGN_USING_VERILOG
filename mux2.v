`timescale 1ns / 1ps
// 2-to-1 multiplexer
module mux2 #(parameter W = 32) (
    input              sel,
    input      [W-1:0] in0,
    input      [W-1:0] in1,
    output     [W-1:0] out
);
    assign out = sel ? in1 : in0;
endmodule
