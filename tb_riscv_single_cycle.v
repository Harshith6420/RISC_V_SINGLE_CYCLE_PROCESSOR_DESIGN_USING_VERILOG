`timescale 1ns / 1ps
// =============================================================================
// Simple testbench for riscv_single_cycle_top
//
// What it does:
//   1. generates a 10 ns clock and a reset pulse
//   2. writes the program into instruction memory and data into data memory
//   3. lets the processor run
//   4. checks the result of each instruction and prints one PASS / FAIL line
//      per instruction, showing its PC and assembly, so a failure tells you
//      exactly WHICH instruction (and which register) went wrong
//
// Expected final values:
//   x1=10  x2=20  x3=30  x4=10  x5=10  x6=30  x7=30  x8=0   x9=20  x10=30
//   x11=5  x12=15 x13=15 x14=16 x15=1  x16=0  x17=-1  x18=1  x19=10 x20=11
//   x21=8  x22=13 x23=1  x24=1
//   dmem[5]=30   dmem[6]=5   (x0 always stays 0)
// =============================================================================
module tb_riscv_single_cycle;

    reg clk;
    reg reset;
    integer errors;     // number of failed checks

    // device under test
    riscv_single_cycle_top dut (.clk(clk), .reset(reset));

    // ---- clock: 10 ns period ----
    initial clk = 0;
    always #5 clk = ~clk;

    // ---- internal signals copied to the top level so they show up in the waveform ----
    wire [31:0] pc           = dut.pc_current;
    wire [31:0] instr        = dut.instr;
    wire        branch_taken = dut.pc_src;
    wire [31:0] alu_result   = dut.alu_result;

    // ---- main test sequence ----
    initial begin
        errors = 0;
        reset  = 1;
        #1;    // small wait so the memories finish their zero-fill first

        // data memory (word index = byte address / 4)
        dut.dmem.mem[0] = 10;
        dut.dmem.mem[1] = 20;
        dut.dmem.mem[2] = 5;

        // instruction memory (program): word index n is at byte address PC = 4*n
        dut.imem.mem[0] = 32'h00002083;   // PC=0   lw   x1, 0(x0)     // x1 = 10
        dut.imem.mem[1] = 32'h00402103;   // PC=4   lw   x2, 4(x0)     // x2 = 20
        dut.imem.mem[2] = 32'h002081B3;   // PC=8   add  x3, x1, x2    // x3 = 30
        dut.imem.mem[3] = 32'h40110233;   // PC=12  sub  x4, x2, x1    // x4 = 10
        dut.imem.mem[4] = 32'h0041F2B3;   // PC=16  and  x5, x3, x4    // x5 = 10
        dut.imem.mem[5] = 32'h0041E333;   // PC=20  or   x6, x3, x4    // x6 = 30
        dut.imem.mem[6] = 32'h00602A23;   // PC=24  sw   x6, 20(x0)    // dmem[5] = 30
        dut.imem.mem[7] = 32'h01402383;   // PC=28  lw   x7, 20(x0)    // x7 = 30
        dut.imem.mem[8] = 32'h00638463;   // PC=32  beq  x7, x6, +8    // TAKEN: skips the next instruction
        dut.imem.mem[9] = 32'h00108433;   // PC=36  add  x8, x1, x1    // skipped, x8 stays 0
        dut.imem.mem[10] = 32'h401384B3;   // PC=40  sub  x9, x7, x1    // x9 = 20
        dut.imem.mem[11] = 32'h00208463;   // PC=44  beq  x1, x2, +8    // NOT taken (10 != 20)
        dut.imem.mem[12] = 32'h00208533;   // PC=48  add  x10, x1, x2   // x10 = 30
        dut.imem.mem[13] = 32'h00802583;   // PC=52  lw   x11, 8(x0)    // x11 = 5
        dut.imem.mem[14] = 32'h00258463;   // PC=56  beq  x11, x2, +8   // NOT taken (5 != 20)
        dut.imem.mem[15] = 32'h00208033;   // PC=60  add  x0, x1, x2    // write to x0 is ignored
        dut.imem.mem[16] = 32'h00B02C23;   // PC=64  sw   x11, 24(x0)   // dmem[6] = 5
        dut.imem.mem[17] = 32'h00508613;   // PC=68  addi x12, x1, 5    // x12 = 15
        dut.imem.mem[18] = 32'hFFB10693;   // PC=72  addi x13, x2, -5   // x13 = 15 (subi = addi with negative imm)
        dut.imem.mem[19] = 32'h00168713;   // PC=76  addi x14, x13, 1   // x14 = 16
        dut.imem.mem[20] = 32'h0020A7B3;   // PC=80  slt  x15, x1, x2   // 10 < 20  -> 1
        dut.imem.mem[21] = 32'h00112833;   // PC=84  slt  x16, x2, x1   // 20 < 10  -> 0
        dut.imem.mem[22] = 32'hFFF00893;   // PC=88  addi x17, x0, -1   // x17 = 0xFFFFFFFF
        dut.imem.mem[23] = 32'h0018A933;   // PC=92  slt  x18, x17, x1  // -1 < 10 (signed) -> 1
        dut.imem.mem[24] = 32'h00002983;   // PC=96  lw   x19, 0(x0)    // x19 = 10
        dut.imem.mem[25] = 32'h00198A13;   // PC=100 addi x20, x19, 1   // x20 = 11
        dut.imem.mem[26] = 32'h00CA7A93;   // PC=104 andi x21, x20, 12  // 11 AND 12 = 8
        dut.imem.mem[27] = 32'h005AEB13;   // PC=108 ori  x22, x21, 5   // 8 OR 5 = 13
        dut.imem.mem[28] = 32'h014B2B93;   // PC=112 slti x23, x22, 20  // 13 < 20 -> 1
        dut.imem.mem[29] = 32'h0008AC13;   // PC=116 slti x24, x17, 0   // -1 < 0 (signed) -> 1
        dut.imem.mem[30] = 32'h00000063;   // PC=120 beq  x0, x0, 0     // halt: branch to itself

        #20 reset = 0;      // release reset after two clock edges
        #600;               // let the program finish

        // ---- check results: one PASS/FAIL line per instruction ----
        $display("");
        $display("================ RESULTS ================");
        if (dut.rf.regs[1] === 32'd10) $display("PASS : %-48s -> x1 = 10", "[PC=0] lw   x1, 0(x0)");
        else begin $display("FAIL : %-48s -> x1 expected 10, got %0d", "[PC=0] lw   x1, 0(x0)", dut.rf.regs[1]); errors = errors + 1; end
        if (dut.rf.regs[2] === 32'd20) $display("PASS : %-48s -> x2 = 20", "[PC=4] lw   x2, 4(x0)");
        else begin $display("FAIL : %-48s -> x2 expected 20, got %0d", "[PC=4] lw   x2, 4(x0)", dut.rf.regs[2]); errors = errors + 1; end
        if (dut.rf.regs[3] === 32'd30) $display("PASS : %-48s -> x3 = 30", "[PC=8] add  x3, x1, x2");
        else begin $display("FAIL : %-48s -> x3 expected 30, got %0d", "[PC=8] add  x3, x1, x2", dut.rf.regs[3]); errors = errors + 1; end
        if (dut.rf.regs[4] === 32'd10) $display("PASS : %-48s -> x4 = 10", "[PC=12] sub  x4, x2, x1");
        else begin $display("FAIL : %-48s -> x4 expected 10, got %0d", "[PC=12] sub  x4, x2, x1", dut.rf.regs[4]); errors = errors + 1; end
        if (dut.rf.regs[5] === 32'd10) $display("PASS : %-48s -> x5 = 10", "[PC=16] and  x5, x3, x4");
        else begin $display("FAIL : %-48s -> x5 expected 10, got %0d", "[PC=16] and  x5, x3, x4", dut.rf.regs[5]); errors = errors + 1; end
        if (dut.rf.regs[6] === 32'd30) $display("PASS : %-48s -> x6 = 30", "[PC=20] or   x6, x3, x4");
        else begin $display("FAIL : %-48s -> x6 expected 30, got %0d", "[PC=20] or   x6, x3, x4", dut.rf.regs[6]); errors = errors + 1; end
        if (dut.dmem.mem[5] === 32'd30) $display("PASS : %-48s -> dmem[5] = 30", "[PC=24] sw   x6, 20(x0)");
        else begin $display("FAIL : %-48s -> dmem[5] expected 30, got %0d", "[PC=24] sw   x6, 20(x0)", dut.dmem.mem[5]); errors = errors + 1; end
        if (dut.rf.regs[7] === 32'd30) $display("PASS : %-48s -> x7 = 30", "[PC=28] lw   x7, 20(x0)");
        else begin $display("FAIL : %-48s -> x7 expected 30, got %0d", "[PC=28] lw   x7, 20(x0)", dut.rf.regs[7]); errors = errors + 1; end
        if (dut.rf.regs[8] === 32'd0) $display("PASS : %-48s -> x8 = 0", "[PC=32] beq x7,x6 taken: instr at PC=36 must be skipped");
        else begin $display("FAIL : %-48s -> x8 expected 0, got %0d", "[PC=32] beq x7,x6 taken: instr at PC=36 must be skipped", dut.rf.regs[8]); errors = errors + 1; end
        if (dut.rf.regs[9] === 32'd20) $display("PASS : %-48s -> x9 = 20", "[PC=40] sub  x9, x7, x1");
        else begin $display("FAIL : %-48s -> x9 expected 20, got %0d", "[PC=40] sub  x9, x7, x1", dut.rf.regs[9]); errors = errors + 1; end
        if (dut.rf.regs[10] === 32'd30) $display("PASS : %-48s -> x10 = 30", "[PC=44] beq x1,x2 not taken: instr at PC=48 must run");
        else begin $display("FAIL : %-48s -> x10 expected 30, got %0d", "[PC=44] beq x1,x2 not taken: instr at PC=48 must run", dut.rf.regs[10]); errors = errors + 1; end
        if (dut.rf.regs[11] === 32'd5) $display("PASS : %-48s -> x11 = 5", "[PC=52] lw   x11, 8(x0)");
        else begin $display("FAIL : %-48s -> x11 expected 5, got %0d", "[PC=52] lw   x11, 8(x0)", dut.rf.regs[11]); errors = errors + 1; end
        if (dut.dmem.mem[6] === 32'd5) $display("PASS : %-48s -> dmem[6] = 5", "[PC=64] sw   x11, 24(x0)");
        else begin $display("FAIL : %-48s -> dmem[6] expected 5, got %0d", "[PC=64] sw   x11, 24(x0)", dut.dmem.mem[6]); errors = errors + 1; end
        if (dut.rf.regs[0] === 32'd0) $display("PASS : %-48s -> x0 = 0", "[PC=60] add  x0, x1, x2");
        else begin $display("FAIL : %-48s -> x0 expected 0, got %0d", "[PC=60] add  x0, x1, x2", dut.rf.regs[0]); errors = errors + 1; end
        if (dut.rf.regs[12] === 32'd15) $display("PASS : %-48s -> x12 = 15", "[PC=68] addi x12, x1, 5");
        else begin $display("FAIL : %-48s -> x12 expected 15, got %0d", "[PC=68] addi x12, x1, 5", dut.rf.regs[12]); errors = errors + 1; end
        if (dut.rf.regs[13] === 32'd15) $display("PASS : %-48s -> x13 = 15", "[PC=72] addi x13, x2, -5");
        else begin $display("FAIL : %-48s -> x13 expected 15, got %0d", "[PC=72] addi x13, x2, -5", dut.rf.regs[13]); errors = errors + 1; end
        if (dut.rf.regs[14] === 32'd16) $display("PASS : %-48s -> x14 = 16", "[PC=76] addi x14, x13, 1");
        else begin $display("FAIL : %-48s -> x14 expected 16, got %0d", "[PC=76] addi x14, x13, 1", dut.rf.regs[14]); errors = errors + 1; end
        if (dut.rf.regs[15] === 32'd1) $display("PASS : %-48s -> x15 = 1", "[PC=80] slt  x15, x1, x2");
        else begin $display("FAIL : %-48s -> x15 expected 1, got %0d", "[PC=80] slt  x15, x1, x2", dut.rf.regs[15]); errors = errors + 1; end
        if (dut.rf.regs[16] === 32'd0) $display("PASS : %-48s -> x16 = 0", "[PC=84] slt  x16, x2, x1");
        else begin $display("FAIL : %-48s -> x16 expected 0, got %0d", "[PC=84] slt  x16, x2, x1", dut.rf.regs[16]); errors = errors + 1; end
        if (dut.rf.regs[17] === 32'hFFFFFFFF) $display("PASS : %-48s -> x17 = 4294967295 (0xFFFFFFFF)", "[PC=88] addi x17, x0, -1");
        else begin $display("FAIL : %-48s -> x17 expected 4294967295 (0xFFFFFFFF), got %0d", "[PC=88] addi x17, x0, -1", dut.rf.regs[17]); errors = errors + 1; end
        if (dut.rf.regs[18] === 32'd1) $display("PASS : %-48s -> x18 = 1", "[PC=92] slt  x18, x17, x1");
        else begin $display("FAIL : %-48s -> x18 expected 1, got %0d", "[PC=92] slt  x18, x17, x1", dut.rf.regs[18]); errors = errors + 1; end
        if (dut.rf.regs[19] === 32'd10) $display("PASS : %-48s -> x19 = 10", "[PC=96] lw   x19, 0(x0)");
        else begin $display("FAIL : %-48s -> x19 expected 10, got %0d", "[PC=96] lw   x19, 0(x0)", dut.rf.regs[19]); errors = errors + 1; end
        if (dut.rf.regs[20] === 32'd11) $display("PASS : %-48s -> x20 = 11", "[PC=100] addi x20, x19, 1");
        else begin $display("FAIL : %-48s -> x20 expected 11, got %0d", "[PC=100] addi x20, x19, 1", dut.rf.regs[20]); errors = errors + 1; end
        if (dut.rf.regs[21] === 32'd8) $display("PASS : %-48s -> x21 = 8", "[PC=104] andi x21, x20, 12");
        else begin $display("FAIL : %-48s -> x21 expected 8, got %0d", "[PC=104] andi x21, x20, 12", dut.rf.regs[21]); errors = errors + 1; end
        if (dut.rf.regs[22] === 32'd13) $display("PASS : %-48s -> x22 = 13", "[PC=108] ori  x22, x21, 5");
        else begin $display("FAIL : %-48s -> x22 expected 13, got %0d", "[PC=108] ori  x22, x21, 5", dut.rf.regs[22]); errors = errors + 1; end
        if (dut.rf.regs[23] === 32'd1) $display("PASS : %-48s -> x23 = 1", "[PC=112] slti x23, x22, 20");
        else begin $display("FAIL : %-48s -> x23 expected 1, got %0d", "[PC=112] slti x23, x22, 20", dut.rf.regs[23]); errors = errors + 1; end
        if (dut.rf.regs[24] === 32'd1) $display("PASS : %-48s -> x24 = 1", "[PC=116] slti x24, x17, 0");
        else begin $display("FAIL : %-48s -> x24 expected 1, got %0d", "[PC=116] slti x24, x17, 0", dut.rf.regs[24]); errors = errors + 1; end

        $display("=========================================");
        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED - see the FAIL lines above (PC shows the instruction)", errors);

        $finish;
    end

endmodule
