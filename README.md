# 8-Bit Simple Processor with Dual L1 Caches & Memory Hierarchy

An end-to-end Verilog HDL implementation of an 8-bit RISC-style processor featuring an extended instruction set architecture (ISA), dual direct-mapped L1 caches (Instruction Cache and Data Cache with write-back/allocate policies), multi-cycle memory latency handling with CPU stall logic, and a custom assembler toolchain.

---

## Architecture Overview

```
                          +-------------------------+
                          |   Instruction Memory    |
                          +------------+------------+
                                       | (16-Byte Blocks)
                                       v
                          +------------+------------+
                          |   L1 Instruction Cache  |
                          +------------+------------+
                                       |
                               32-bit  | icache_busywait
                            Instruction|
                                       v
+-------------+  PC    +---------------+---------------+   busywait   +-------------------+
| Program     |<-------|                               |<-------------|  Stall / Control  |
| Counter(PC) |------->|           CPU CORE            |              |     Logic         |
+-------------+        |                               |              +-------------------+
                       |  +-------------------------+  |
                       |  |      Control Unit       |  |
                       |  +-------------------------+  |
                       |  +-------------------------+  |
                       |  |  8x8 Reg File (R0 - R7) |  |
                       |  +-------------------------+  |
                       |  +-------------------------+  |
                       |  | Extended ALU (Add, Sub, |  |
                       |  |  And, Or, Mul, Shifts)  |  |
                       |  +-------------------------+  |
                       +---------------+---------------+
                                       |
                     Address, Writedata| Readdata, dcache_busywait
                                       v
                          +------------+------------+
                          |     L1 Data Cache       |
                          | (Write-Back & Allocate) |
                          +------------+------------+
                                       |
                                       v
                          +------------+------------+
                          |       Data Memory       |
                          +-------------------------+
```

### Key Highlights
- **Single-Cycle Datapath with Memory Stalling**: Core execution executes in a single cycle when cache hits occur; CPU dynamically stalls via a global `busywait` signal when servicing cache misses or memory transfers.
- **L1 Data Cache (`dcache.v`)**:
  - Direct-mapped cache architecture consisting of 8 blocks (4 bytes per block).
  - Hit/Miss detection with tag matching and valid bit validation.
  - Write-Back and Write-Allocate policies tracked using dirty bits to minimize main memory traffic.
- **L1 Instruction Cache (`instruction_cache.v`)**:
  - Direct-mapped instruction cache with 16-byte block fetches from `instruction_memory.v`.
- **Extended ALU (`alu.v`)**:
  - Basic arithmetic & logic: Addition, 2's complement Subtraction, Bitwise AND, Bitwise OR, Forwarding.
  - Extended ISA: Dedicated hardware 8-bit Multiplier (`mul_module.v`), Logical Shift Left/Right (`shift_left_module.v`, `shift_right_module.v`), Arithmetic Shift Right (`sra_module.v`), and Rotate Right (`rotate_module.v`).
- **Register File (`reg_file.v`)**:
  - Eight 8-bit general-purpose registers (`R0` through `R7`).
  - Asynchronous dual read ports and synchronous write on the positive clock edge with write-enable gating during memory stalls (`write_enable && !busywait`).
- **Flow Control**:
  - Unconditional jump (`j`) with 2's complement relative offset calculation.
  - Conditional branch on equal (`beq`) evaluated using the ALU `ZERO` flag.

---

## Repository Structure

```
.
├── .gitignore                   # Excludes build artifacts, waveforms, and temporary files
├── README.md                    # Main project documentation and simulation guide
│
├── src/                         # Verilog HDL Register-Transfer Level (RTL) source files
│   ├── cpu.v                    # Top-level CPU datapath & pipeline integration
│   ├── control_unit.v           # Main opcode decoder & control signal generator
│   ├── reg_file.v               # 8x8 General-Purpose Register File
│   ├── alu.v                    # Top-level ALU multiplexer & zero flag detection
│   ├── add_module.v             # 8-bit Adder module
│   ├── and_module.v             # 8-bit Bitwise AND module
│   ├── or_module.v              # 8-bit Bitwise OR module
│   ├── forward_module.v         # Data forwarding bypass module
│   ├── mul_module.v             # 8-bit Hardware Multiplier
│   ├── shift_module.v           # Unified Shifter module
│   ├── shift_left_module.v      # Logical Shift Left (SLL)
│   ├── shift_right_module.v     # Logical Shift Right (SRL)
│   ├── sra_module.v             # Arithmetic Shift Right (SRA)
│   ├── rotate_module.v          # Rotate Right (ROR)
│   ├── dcache.v                 # L1 Direct-Mapped Data Cache
│   ├── data_memory.v            # Main Data Memory module
│   ├── instruction_cache.v      # L1 Direct-Mapped Instruction Cache
│   ├── instruction_memory.v     # Main Instruction Memory module
│   └── memory.v                 # Standalone single-cycle memory module
│
├── testbench/                   # Verification testbenches and simulation assets
│   ├── cpu_tb.v                 # Comprehensive CPU system testbench with waveform dumping
│   ├── alu_tb.v                 # ALU functional verification testbench
│   ├── reg_file_tb.v            # Register file timing and read/write testbench
│   ├── add_tb.v                 # Adder testbench
│   ├── and_tb.v                 # AND unit testbench
│   ├── or_tb.v                  # OR unit testbench
│   ├── forward_tb.v             # Forwarding unit testbench
│   └── instr_mem.mem            # Generated binary instruction memory image
│
├── tools/                       # Assembler & utility scripts
│   ├── CO2070Assembler.c        # Custom two-pass ISA assembler in C
│   └── generate_memory_image.sh # Shell script to assemble .s code into Verilog .mem format
│
└── programs/                    # Assembly test programs & benchmarks
    ├── benchmarks/              # Programs targeting the Simple Processor ISA
    │   ├── Fibonacci.s          # Fibonacci sequence calculation benchmark
    │   ├── Fibonacci.s.machine  # Assembled machine code for Fibonacci
    │   ├── sample.s             # Sample arithmetic and control flow program
    │   ├── sample.s.machine     # Assembled machine code for sample program
    │   ├── sample_program.s     # Jump and branch verification program
    │   ├── mult_program.s       # Extended ISA multiplication test
    │   ├── shift_program.s      # Extended ISA logical shift test
    │   ├── sra_program.s        # Extended ISA arithmetic shift test
    │   └── load_store_program.s # Memory and Cache load/store verification
    └── riscv/                   # Baseline RISC-V assembly tasks (Ripes simulator)
        ├── task1.s              # Basic operations and arithmetic
        ├── task2.s              # Loops and conditionals
        ├── task3a.s             # Function call convention
        ├── task3b.s             # Subroutine with parameters
        └── task3c.s             # Recursive procedure implementation
```

---

## Instruction Set Architecture (ISA)

All instructions are encoded into **32-bit words**:

| Field | Bits | Description |
|---|---|---|
| **OPCODE** | `[31:24]` | 8-bit operation identifier |
| **DEST (RD / IMM)** | `[23:16]` | Destination register (`0-7`) or 8-bit branch/jump immediate offset |
| **SRC1 (RT)** | `[15:08]` | First source register (`0-7`) |
| **SRC2 (RS / IMM)** | `[07:00]` | Second source register (`0-7`) or 8-bit immediate value |

### Supported Instructions

| Mnemonic | Format Example | Operation | Description |
|---|---|---|---|
| `loadi` | `loadi 1 0x05` | `R[dest] = IMM` | Load 8-bit immediate value into register |
| `mov` | `mov 2 1` | `R[dest] = R[src1]` | Move value from source register to destination |
| `add` | `add 3 1 2` | `R[dest] = R[src1] + R[src2]` | Addition |
| `sub` | `sub 3 1 2` | `R[dest] = R[src1] - R[src2]` | Subtraction via 2's complement |
| `and` | `and 3 1 2` | `R[dest] = R[src1] & R[src2]` | Bitwise logical AND |
| `or` | `or 3 1 2` | `R[dest] = R[src1] \| R[src2]` | Bitwise logical OR |
| `j` | `j 0x04` | `PC = PC + 4 + (IMM << 2)` | Unconditional jump relative to PC |
| `beq` | `beq 0x02 1 2` | `if (R[rt] == R[rs]) PC += ...` | Branch if equal |
| `lwd` | `lwd 1 0x20` | `R[dest] = Mem[IMM]` | Load word from direct memory address |
| `lwi` | `lwi 1 2` | `R[dest] = Mem[R[src]]` | Load word from indirect address in register |
| `swd` | `swd 1 0x20` | `Mem[IMM] = R[src]` | Store word to direct memory address |
| `swi` | `swi 1 2` | `Mem[R[dest]] = R[src]` | Store word to indirect address in register |
| `mult` | `mult 3 1 2` | `R[dest] = R[src1] * R[src2]` | 8-bit unsigned hardware multiplication |
| `sll` | `sll 3 1 2` | `R[dest] = R[src1] << R[src2]` | Shift left logical |
| `srl` | `srl 3 1 2` | `R[dest] = R[src1] >> R[src2]` | Shift right logical |
| `sra` | `sra 3 1 2` | `R[dest] = R[src1] >>> R[src2]` | Shift right arithmetic (sign-extended) |
| `ror` | `ror 3 1 2` | `R[dest] = R[src1] rot_right R[src2]` | Rotate right |

---

## Getting Started & Simulation

### Prerequisites
- **Icarus Verilog** (`iverilog`) & **VVP** runtime
- **GTKWave** (Waveform viewer)
- **GCC** (to compile the assembler)

### 1. Compile the Assembler
```bash
cd tools
gcc CO2070Assembler.c -o CO2070Assembler
```

### 2. Assemble an Assembly Program to Memory Image
Use the provided shell script to convert an assembly file into a Verilog-compatible `.mem` file:
```bash
./generate_memory_image.sh ../programs/benchmarks/Fibonacci.s
cp instr_mem.mem ../testbench/
```

### 3. Simulate the Processor
Run the complete processor simulation using Icarus Verilog:
```bash
cd testbench
iverilog -o cpu_sim ../src/*.v cpu_tb.v
vvp cpu_sim
```

### 4. View Waveforms in GTKWave
```bash
gtkwave cpu_wavedata.vcd
```

---

## Verification & Test Suite

Individual sub-modules can be verified independently using their dedicated testbenches in `testbench/`:
- **ALU Verification**:
  ```bash
  iverilog -o alu_sim src/alu.v src/add_module.v src/and_module.v src/or_module.v src/forward_module.v testbench/alu_tb.v
  vvp alu_sim
  ```
- **Register File Verification**:
  ```bash
  iverilog -o reg_sim src/reg_file.v testbench/reg_file_tb.v
  vvp reg_sim
  ```

---

## Author

- **Yasas Dewshan** (E/22/074)  
  Department of Computer Engineering, Faculty of Engineering,  
  University of Peradeniya  
  Course: CO2070 / CO222 Computer Architecture
