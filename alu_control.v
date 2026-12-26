`timescale 1ns / 1ps
// ALU Control: converts aluop + funct fields to a 4-bit ALU control code
//   0000 = AND, 0001 = OR, 0010 = ADD, 0110 = SUB, 0111 = SLT
module alu_control (
    input      [1:0] aluop,
    input      [2:0] funct3,
    input            funct7_5,    // instr[30]
    output reg [3:0] alu_ctrl
);
    always @(*) begin
        case (aluop)
            2'b00:   alu_ctrl = 4'b0010;                 // lw / sw -> ADD
            2'b01:   alu_ctrl = 4'b0110;                 // beq     -> SUB
            2'b11: begin                                 // I-type ALU (no SUB: use addi with negative imm)
                case (funct3)
                    3'b000:  alu_ctrl = 4'b0010;                      // ADDI
                    3'b111:  alu_ctrl = 4'b0000;                      // ANDI
                    3'b110:  alu_ctrl = 4'b0001;                      // ORI
                    3'b010:  alu_ctrl = 4'b0111;                      // SLTI
                    default: alu_ctrl = 4'b0010;
                endcase
            end
            2'b10: begin                                 // R-type
                case (funct3)
                    3'b000:  alu_ctrl = funct7_5 ? 4'b0110 : 4'b0010; // SUB : ADD
                    3'b111:  alu_ctrl = 4'b0000;                      // AND
                    3'b110:  alu_ctrl = 4'b0001;                      // OR
                    3'b010:  alu_ctrl = 4'b0111;                      // SLT
                    default: alu_ctrl = 4'b0010;
                endcase
            end
            default: alu_ctrl = 4'b0010;
        endcase
    end
endmodule
