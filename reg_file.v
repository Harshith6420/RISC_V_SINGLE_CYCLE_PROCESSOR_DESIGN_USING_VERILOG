`timescale 1ns / 1ps
// Register File: 32 x 32-bit, 2 read ports, 1 write port
// - x0 is hard-wired to zero (reads give 0, writes are ignored)
// - Write on posedge clk, reads are combinational
module reg_file (
    input         clk,
    input         we,         // write enable (regwrite)
    input  [4:0]  ra1,        // read address 1 (rs1)
    input  [4:0]  ra2,        // read address 2 (rs2)
    input  [4:0]  wa,         // write address (rd)
    input  [31:0] wd,         // write data
    output [31:0] rd1,
    output [31:0] rd2
);
    reg [31:0] regs [0:31];
    integer i;

    initial begin
        for (i = 0; i < 32; i = i + 1)
            regs[i] = 32'b0;
    end

    always @(posedge clk) begin
        if (we && (wa != 5'd0))
            regs[wa] <= wd;
    end

    assign rd1 = (ra1 == 5'd0) ? 32'b0 : regs[ra1];
    assign rd2 = (ra2 == 5'd0) ? 32'b0 : regs[ra2];
endmodule
