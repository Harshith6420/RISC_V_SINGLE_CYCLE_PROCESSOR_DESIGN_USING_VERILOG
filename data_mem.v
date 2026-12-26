`timescale 1ns / 1ps
// Data Memory: word addressed, synchronous write, combinational read
module data_mem #(parameter DEPTH = 256) (
    input         clk,
    input         memread,
    input         memwrite,
    input  [31:0] addr,       // byte address
    input  [31:0] wdata,
    output [31:0] rdata
);
    reg [31:0] mem [0:DEPTH-1];
    integer i;

    initial begin
        for (i = 0; i < DEPTH; i = i + 1)
            mem[i] = 32'b0;
    end

    always @(posedge clk) begin
        if (memwrite)
            mem[addr[9:2]] <= wdata;
    end

    assign rdata = memread ? mem[addr[9:2]] : 32'b0;
endmodule
