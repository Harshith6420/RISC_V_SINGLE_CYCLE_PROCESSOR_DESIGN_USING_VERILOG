`timescale 1ns / 1ps
// Program Counter register: holds the address of the current instruction
module pc (
    input             clk,
    input             reset,      // synchronous, active high
    input      [31:0] pc_next,    // PC + 4, or branch target
    output reg [31:0] pc_out
);
    always @(posedge clk) begin
        if (reset) pc_out <= 32'b0;
        else       pc_out <= pc_next;
    end
endmodule
