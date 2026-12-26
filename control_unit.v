`timescale 1ns / 1ps
// Main Control Unit (decodes the opcode)
// Supported: R-type (add, sub, and, or, slt), I-type ALU (addi, andi, ori, slti),
//            lw, sw, beq
module control_unit (
    input      [6:0] opcode,
    output reg       regwrite,   // write result to register file
    output reg       memtoreg,   // 1 = write loaded data, 0 = write ALU result
    output reg       memread,    // read data memory (lw)
    output reg       memwrite,   // write data memory (sw)
    output reg       branch,     // instruction is beq
    output reg       alusrc,     // ALU operand B: 0 = rs2, 1 = immediate
    output reg [1:0] aluop       // 00 = add (lw/sw), 01 = sub (beq),
                                 // 10 = R-type (funct3/funct7), 11 = I-type ALU (funct3)
);
    localparam OP_RTYPE = 7'b0110011;   // add, sub, and, or, slt
    localparam OP_ITYPE = 7'b0010011;   // addi, andi, ori, slti
    localparam OP_LOAD  = 7'b0000011;   // lw
    localparam OP_STORE = 7'b0100011;   // sw
    localparam OP_BEQ   = 7'b1100011;   // beq

    always @(*) begin
        // defaults: instruction does nothing (also used for unknown opcodes)
        regwrite = 1'b0; memtoreg = 1'b0; memread = 1'b0; memwrite = 1'b0;
        branch   = 1'b0; alusrc   = 1'b0; aluop   = 2'b00;

        case (opcode)
            OP_RTYPE: begin
                regwrite = 1'b1;
                aluop    = 2'b10;
            end
            OP_ITYPE: begin
                regwrite = 1'b1;
                alusrc   = 1'b1;
                aluop    = 2'b11;
            end
            OP_LOAD: begin
                regwrite = 1'b1;
                memtoreg = 1'b1;
                memread  = 1'b1;
                alusrc   = 1'b1;
                aluop    = 2'b00;
            end
            OP_STORE: begin
                memwrite = 1'b1;
                alusrc   = 1'b1;
                aluop    = 2'b00;
            end
            OP_BEQ: begin
                branch   = 1'b1;
                aluop    = 2'b01;
            end
            default: ;
        endcase
    end
endmodule
