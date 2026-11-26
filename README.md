# RV32I 5-Stage Pipelined Processor

## Overview

A 32-bit, five-stage pipelined RISC-V processor based on the RV32I instruction set architecture, designed and implemented from scratch using Verilog HDL in Xilinx Vivado.

The processor incorporates data forwarding, hazard detection, pipeline stalling and control hazard resolution to handle instruction dependencies and ensure correct program execution. The design is functionally verified using a self-checking testbench comprising 70 test cases.

## Key Features

- 32-bit RISC-V integer architecture
- Five-stage pipelined datapath
- 32 general-purpose registers with hardwired zero register (x0)
- Data forwarding from MEM and WB stages
- Load-use hazard detection and pipeline stalling
- Control hazard resolution through pipeline flushing
- Register file write-back bypassing
- Byte, halfword and word memory operations
- Signed and unsigned arithmetic and comparison operations
- Conditional branching and unconditional jumps
- Automated verification with 70 functional checks

## Processor Architecture

The processor is divided into five pipeline stages:

| Stage | Description |
|---|---|
| IF – Instruction Fetch | Program counter update and instruction fetching |
| ID – Instruction Decode | Instruction decoding, register access and immediate generation |
| EX – Execute | ALU operations, address calculation and branch resolution |
| MEM – Memory Access | Data memory read and write operations |
| WB – Write Back | Writing results to the register file |

The stages are interconnected using four pipeline registers: IF/ID, ID/EX, EX/MEM and MEM/WB.

## Supported Instructions

| Instruction Category | Instructions |
|---|---|
| R-Type | ADD, SUB, AND, OR, XOR, SLL, SRL, SRA, SLT, SLTU |
| I-Type Arithmetic | ADDI, ANDI, ORI, XORI, SLLI, SRLI, SRAI, SLTI, SLTIU |
| Load | LB, LH, LW, LBU, LHU |
| Store | SB, SH, SW |
| Branch | BEQ, BNE, BLT, BGE, BLTU, BGEU |
| Upper Immediate | LUI, AUIPC |
| Jump | JAL, JALR |

ECALL, EBREAK and unsupported opcodes are treated as NOPs in the current implementation.

## Hazard Handling

### Data Hazards

- Forwarding from EX/MEM and MEM/WB pipeline stages.
- Priority-based forwarding to select the most recent result.
- Forwarding support for both ALU operands.
- Register file write-first bypassing.
- Prevention of forwarding to or from the hardwired zero register.

### Load-Use Hazards

- Automatic detection of dependencies on pending load instructions.
- Stalling of the Program Counter and IF/ID pipeline register.
- Bubble insertion into the ID/EX pipeline register.

### Control Hazards

- Branch and jump resolution in the execution stage.
- Program Counter redirection.
- Flushing of wrong-path instructions.
- Prevention of unintended register and memory updates.

## RTL Modules

| Module | Description |
|---|---|
| top.v | Top-level pipelined processor integration |
| PC.v | Program Counter |
| inst_reg.v | Instruction memory |
| Register.v | Register file |
| Controller.v | Instruction decoder and control unit |
| Imm
