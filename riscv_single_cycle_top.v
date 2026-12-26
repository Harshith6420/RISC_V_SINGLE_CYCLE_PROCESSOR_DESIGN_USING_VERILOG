`timescale 1ns / 1ps
// =============================================================================
// Single-cycle RV32I subset processor
//   Instructions : add, sub, and, or, slt, addi, andi, ori, slti, lw, sw, beq
//   Memories     : separate instruction memory, register file, data memory
//   One instruction completes per clock cycle (CPI = 1); no hazards possible.
// =============================================================================
module riscv_single_cycle_top (
    input clk,
    input reset          // synchronous, active high
);

    // ---------------- Fetch ----------------
    wire [31:0] pc_current, pc_plus4, pc_next, branch_target, instr;
    wire        pc_src;

    pc pc_reg (
        .clk(clk), .reset(reset),
        .pc_next(pc_next), .pc_out(pc_current)
    );

    adder pc_adder (.a(pc_current), .b(32'd4), .y(pc_plus4));

    instr_mem imem (.addr(pc_current), .instr(instr));

    // ---------------- Decode ----------------
    wire [4:0]  rs1      = instr[19:15];
    wire [4:0]  rs2      = instr[24:20];
    wire [4:0]  rd       = instr[11:7];
    wire [2:0]  funct3   = instr[14:12];
    wire        funct7_5 = instr[30];

    wire        regwrite, memtoreg, memread, memwrite, branch, alusrc;
    wire [1:0]  aluop;
    wire [31:0] rs1_data, rs2_data, imm, write_data;

    control_unit cu (
        .opcode(instr[6:0]),
        .regwrite(regwrite), .memtoreg(memtoreg),
        .memread(memread),   .memwrite(memwrite),
        .branch(branch),     .alusrc(alusrc),
        .aluop(aluop)
    );

    reg_file rf (
        .clk(clk), .we(regwrite),
        .ra1(rs1), .ra2(rs2),
        .wa(rd),   .wd(write_data),
        .rd1(rs1_data), .rd2(rs2_data)
    );

    imm_gen ig (.instr(instr), .imm(imm));

    // ---------------- Execute ----------------
    wire [31:0] alu_b, alu_result, mem_read_data;
    wire [3:0]  alu_ctrl;
    wire        zero;

    mux2 #(32) alusrc_mux (.sel(alusrc), .in0(rs2_data), .in1(imm), .out(alu_b));

    alu_control actrl (
        .aluop(aluop), .funct3(funct3), .funct7_5(funct7_5),
        .alu_ctrl(alu_ctrl)
    );

    alu alu0 (
        .a(rs1_data), .b(alu_b), .alu_ctrl(alu_ctrl),
        .result(alu_result), .zero(zero)
    );

    adder branch_adder (.a(pc_current), .b(imm), .y(branch_target));

    assign pc_src = branch & zero;

    mux2 #(32) pc_mux (.sel(pc_src), .in0(pc_plus4), .in1(branch_target), .out(pc_next));

    // ---------------- Memory ----------------
    data_mem dmem (
        .clk(clk),
        .memread(memread), .memwrite(memwrite),
        .addr(alu_result), .wdata(rs2_data),
        .rdata(mem_read_data)
    );

    // ---------------- Write back ----------------
    mux2 #(32) wb_mux (.sel(memtoreg), .in0(alu_result), .in1(mem_read_data), .out(write_data));

endmodule
