`timescale 1ns / 1ps
// Instruction Memory (read-only, word addressed, combinational read)
module instr_mem #(parameter DEPTH = 256) (
    input  [31:0] addr,      // byte address
    output [31:0] instr
);
    reg [31:0] mem [0:DEPTH-1];
    integer i;

    initial begin
        for (i = 0; i < DEPTH; i = i + 1)
            mem[i] = 32'b0;          // 0x00000000 behaves as a NOP in this design
    end

    assign instr = mem[addr[9:2]];   // DEPTH = 256 -> 8 index bits
endmodule
