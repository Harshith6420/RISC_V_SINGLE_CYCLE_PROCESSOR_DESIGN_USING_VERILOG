# RISC_V_SINGLE_CYCLE_PROCESSOR_DESIGN_USING_VERILOG
## Overview

This project presents the RTL design and functional verification of a **32-bit Single-Cycle RISC-V Processor based on the RV32I instruction set architecture (ISA)** using Verilog HDL.

The processor implements a simplified subset of the RV32I instruction set, supporting arithmetic, logical, immediate, load, store, and conditional branch instructions.

The design follows a single-cycle datapath architecture, where instruction fetch, instruction decode, execution, memory access, and write-back are completed within a single clock cycle.

The processor consists of a Program Counter (PC), Instruction Memory, Register File, Control Unit, ALU, Immediate Generator, Data Memory, multiplexers, and supporting arithmetic units.

A dedicated Verilog testbench is developed to verify instruction execution, register updates, memory operations, and branch behavior. Functional simulation is performed using Xilinx Vivado.

## Key Features

- 32-bit single-cycle RISC-V processor architecture.
- Implementation of a subset of the RV32I instruction set.
- 32 general-purpose registers (x0–x31), each 32 bits wide.
- Dedicated instruction and data memories.
- Arithmetic and logical operations using a 32-bit ALU.
- Immediate generation for I-type, S-type, and B-type instructions.
- Instruction decoding using a main control unit and ALU control unit.
- Conditional branching using the BEQ instruction.
- Load and store operations for data memory access.
- Two read ports and one write port in the register file.
- Hardwired zero register (x0).
- Functional verification using a self-checking Verilog testbench.
- Simulation and waveform analysis using Xilinx Vivado.

## Processor Architecture

The processor follows a single-cycle datapath architecture consisting of the following five major stages:

1. Instruction Fetch
2. Instruction Decode
3. Execute
4. Memory Access
5. Write Back

### 1. Instruction Fetch (IF)

The instruction fetch stage retrieves instructions from the instruction memory using the address provided by the Program Counter (PC).

- The Program Counter stores the address of the current instruction.
- The instruction memory provides the corresponding 32-bit instruction.
- A 32-bit adder calculates the next sequential instruction address (PC + 4).
- A multiplexer selects between the sequential address and the branch target address.

### 2. Instruction Decode (ID)

The instruction decode stage identifies the instruction type and generates the required control signals.

- The Control Unit decodes the opcode.
- The Register File reads the source operands (rs1 and rs2).
- The Immediate Generator extracts and sign-extends the immediate value.
- The ALU Control Unit determines the required ALU operation using the instruction fields and ALU operation signals.

### 3. Execute (EX)

The execute stage performs arithmetic, logical, and comparison operations.

- The 32-bit ALU performs ADD, SUB, AND, OR, and SLT operations.
- An operand multiplexer selects between the second register operand and the generated immediate.
- The branch comparison is performed using the ALU zero flag.
- A branch target adder calculates PC + immediate for conditional branching.

### 4. Memory Access (MEM)

The memory access stage handles load and store instructions.

- Load Word (LW) reads data from the data memory.
- Store Word (SW) writes register data into the data memory.
- Memory read and write operations are controlled by the main Control Unit.

### 5. Write Back (WB)

The write-back stage updates the destination register with the appropriate result.

- A multiplexer selects between the ALU result and data memory output.
- The selected value is written into the destination register when register write enable is asserted.
- Writes to register x0 are ignored, maintaining its constant zero value.

## Supported Instruction Set

The processor implements the following RV32I instruction subset:

### R-Type Instructions

| Instruction | Operation | Description |
|---|---|---|
| ADD | rd = rs1 + rs2 | Addition |
| SUB | rd = rs1 - rs2 | Subtraction |
| AND | rd = rs1 & rs2 | Bitwise AND |
| OR | rd = rs1 \| rs2 | Bitwise OR |
| SLT | rd = (rs1 < rs2) | Signed Set Less Than |

### I-Type Instructions

| Instruction | Operation | Description |
|---|---|---|
| ADDI | rd = rs1 + imm | Add Immediate |
| ANDI | rd = rs1 & imm | AND Immediate |
| ORI | rd = rs1 \| imm | OR Immediate |
| SLTI | rd = (rs1 < imm) | Signed Set Less Than Immediate |
| LW | rd = MEM[rs1 + imm] | Load Word |

### S-Type Instructions

| Instruction | Operation | Description |
|---|---|---|
| SW | MEM[rs1 + imm] = rs2 | Store Word |

### B-Type Instructions

| Instruction | Operation | Description |
|---|---|---|
| BEQ | if (rs1 == rs2) PC = PC + imm | Branch if Equal |

**Note:** This project implements a subset of RV32I instructions and is not a complete RV32I processor implementation.

## Functional Modules

The processor is implemented using the following Verilog modules.

| File Name | Module Description |
|---|---|
| `riscv_single_cycle_top.v` | Top-level processor integrating all functional units |
| `pc.v` | Program Counter register |
| `adder.v` | 32-bit adder for PC increment and branch target calculation |
| `instr_mem.v` | Instruction memory |
| `reg_file.v` | 32 × 32-bit register file with two read ports and one write port |
| `control_unit.v` | Main instruction decoding and control signal generation |
| `alu.v` | 32-bit Arithmetic Logic Unit |
| `alu_control.v` | ALU operation decoding |
| `imm_gen.v` | Immediate generation and sign extension |
| `data_mem.v` | Data memory for load and store operations |
| `mux2.v` | Parameterized 2-to-1 multiplexer |
| `tb_riscv_single_cycle.v` | Testbench for functional verification |

## Working Principle

The processor executes instructions using a single-cycle datapath.

1. The Program Counter provides the address of the instruction.
2. The instruction memory fetches the corresponding instruction.
3. The Control Unit decodes the opcode and generates control signals.
4. The Register File provides the required source operands.
5. The Immediate Generator generates the immediate operand when required.
6. The ALU performs the specified arithmetic, logical, or comparison operation.
7. For load and store instructions, the data memory performs the required operation.
8. The write-back multiplexer selects the ALU result or memory data.
9. The destination register is updated on the active clock edge.
10. The PC is updated with either PC + 4 or the branch target address.

Since the processor uses a single-cycle architecture, each instruction completes in one clock cycle.

## Design Specifications

| Parameter | Specification |
|---|---|
| Processor Architecture | RISC-V |
| ISA | RV32I Subset |
| Datapath Width | 32 bits |
| Register Count | 32 |
| Register Width | 32 bits |
| Program Counter Width | 32 bits |
| Instruction Width | 32 bits |
| Instruction Memory | 256 × 32 bits |
| Data Memory | 256 × 32 bits |
| ALU Width | 32 bits |
| Memory Organization | Separate Instruction and Data Memories |
| Reset | Synchronous, Active High |
| Processor Architecture Type | Single Cycle |
| HDL | Verilog |

## Simulation and Functional Verification

The processor is functionally simulated using **Xilinx Vivado**.

A dedicated testbench (`tb_riscv_single_cycle.v`) is developed to verify the functionality of the processor by loading instructions into the instruction memory and initializing the data memory.

The testbench generates a clock signal with a 10 ns time period and applies a synchronous reset before starting instruction execution.

### Testbench Verification

The testbench verifies the following operations:

**1. Arithmetic Operations**
- ADD
- SUB
- ADDI

**2. Logical Operations**
- AND
- OR
- ANDI
- ORI

**3. Comparison Operations**
- SLT
- SLTI

**4. Memory Operations**
- LW
- SW
- Verification of data memory updates and register write-back.

**5. Branch Operations**
- BEQ with a taken branch condition.
- BEQ with a not-taken branch condition.
- Verification of instruction skipping during a taken branch.

**6. Register File Verification**
- Destination register updates.
- Signed arithmetic results.
- Verification that register x0 always retains zero.

### Simulation Results

The following section presents the functional simulation waveforms obtained using Xilinx Vivado.

The simulation results demonstrate instruction execution, datapath operation, register updates, memory transactions, and conditional branch behavior.

<img width="1917" height="657" alt="image" src="https://github.com/user-attachments/assets/b177aaa1-8ffc-408c-a5c5-3de12844093c" />
<img width="1916" height="640" alt="image" src="https://github.com/user-attachments/assets/3eb054f8-a891-495b-a30d-c3d5f789a9c8" />
<img width="1910" height="633" alt="image" src="https://github.com/user-attachments/assets/1a2883f5-e454-46d5-8cd1-445a9e165070" />



## Testbench Expected Results

The testbench checks the expected values of the destination registers and selected data memory locations.

| Register / Memory | Expected Value |
|---|---:|
| x1 | 10 |
| x2 | 20 |
| x3 | 30 |
| x4 | 10 |
| x5 | 10 |
| x6 | 30 |
| x7 | 30 |
| x8 | 0 |
| x9 | 20 |
| x10 | 30 |
| x11 | 5 |
| x12 | 15 |
| x13 | 15 |
| x14 | 16 |
| x15 | 1 |
| x16 | 0 |
| x17 | -1 (0xFFFFFFFF) |
| x18 | 1 |
| x19 | 10 |
| x20 | 11 |
| x21 | 8 |
| x22 | 13 |
| x23 | 1 |
| x24 | 1 |
| Data Memory [5] | 30 |
| Data Memory [6] | 5 |

The testbench performs PASS/FAIL checks against the expected register and memory values and displays the final verification status in the simulation console.

## Repository Structure

```text
RISC_V_SINGLE_CYCLE_PROCESSOR_DESIGN_USING_VERILOG/
│
├── adder.v
├── alu.v
├── alu_control.v
├── control_unit.v
├── data_mem.v
├── imm_gen.v
├── instr_mem.v
├── mux2.v
├── pc.v
├── reg_file.v
├── riscv_single_cycle_top.v
├── tb_riscv_single_cycle.v
│
├── LICENSE
└── README.md
```

## Tools and Technologies

- **Hardware Description Language:** Verilog HDL
- **Simulation Tool:** Xilinx Vivado
- **Processor Architecture:** RISC-V (RV32I subset)
- **Design Domain:** Digital VLSI Design
- **Concepts:** Single-Cycle Datapath, Instruction Decoding, ALU Design, Register File, Memory Interfacing, Immediate Generation, Branch Control, and RTL Verification.

## Applications

- Processor architecture and microprocessor design.
- Digital system design and implementation.
- RISC-V based embedded systems.
- Computer architecture education and research.
- FPGA-based processor prototyping.
- Understanding RTL design and processor datapath implementation.

## Future Improvements

- Extend the processor to support the complete RV32I instruction set.
- Implement additional instructions such as JAL, JALR, LUI, and AUIPC.
- Introduce byte and halfword memory access instructions.
- Implement hardware support for additional branch conditions.
- Perform FPGA implementation and resource utilization analysis.
- Perform synthesis and timing analysis.
- Explore a pipelined RISC-V processor architecture.

## Author

**Harshith Ambati**

GitHub: [Harshith6420](https://github.com/Harshith6420)

---

*This project demonstrates the RTL implementation and functional verification of a 32-bit single-cycle RISC-V processor using Verilog HDL.*
