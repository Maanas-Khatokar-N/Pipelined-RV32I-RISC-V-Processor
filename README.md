<div align="center">

# 5-stage Pipelined RV32I RISC-V Processor

</div>

This project is a Verilog implementation of an **RV32I RISC-V processor**, featuring both a **single-cycle design** and a **5-stage pipelined design**.

The pipelined processor is organized into IF, ID, EX, MEM, and WB stages with dedicated pipeline registers. It supports forwarding, load-use hazard stalling, branch/jump flushing, ALU control, register file operations, and instruction/data memory access.

The design is verified using module-level testbenches, processor-level tests, hazard-specific tests, and complete `.mem` program simulations.

---

## Architecture

<div align="center">

### 5-Stage Pipeline Datapath

<table>
<tr>
<td align="center">🟦<br><b>IF</b><br><sub>Instruction Fetch</sub></td>
<td align="center">→</td>
<td align="center">🟩<br><b>ID</b><br><sub>Instruction Decode</sub></td>
<td align="center">→</td>
<td align="center">🟨<br><b>EX</b><br><sub>Execute</sub></td>
<td align="center">→</td>
<td align="center">🟧<br><b>MEM</b><br><sub>Memory Access</sub></td>
<td align="center">→</td>
<td align="center">🟥<br><b>WB</b><br><sub>Write Back</sub></td>
</tr>
</table>

</div>

```mermaid
flowchart LR
    PC[("🎯 Program Counter")] --> IF["🟦 IF Stage"]
    IF --> IFID[/"IF/ID Register"/]
    IFID --> ID["🟩 ID Stage"]
    ID --> IDEX[/"ID/EX Register"/]
    IDEX --> EX["🟨 EX Stage"]
    EX --> EXMEM[/"EX/MEM Register"/]
    EXMEM --> MEM["🟧 MEM Stage"]
    MEM --> MEMWB[/"MEM/WB Register"/]
    MEMWB --> WB["🟥 WB Stage"]
    WB -. "Register Write Back" .-> ID

    style PC fill:#1e1e2e,stroke:#89b4fa,stroke-width:2px,color:#fff
    style IF fill:#1e3a5f,stroke:#74c7ec,stroke-width:2px,color:#fff
    style ID fill:#1e4f3a,stroke:#a6e3a1,stroke-width:2px,color:#fff
    style EX fill:#5f4f1e,stroke:#f9e2af,stroke-width:2px,color:#fff
    style MEM fill:#5f3a1e,stroke:#fab387,stroke-width:2px,color:#fff
    style WB fill:#5f1e2a,stroke:#f38ba8,stroke-width:2px,color:#fff
```

<br/>

<div align="center">

| Stage | Role |
|:---:|:---|
| 🟦 **IF** | Fetches instruction from instruction memory and computes the next PC |
| 🟩 **ID** | Decodes instruction, reads registers, generates immediates and control signals |
| 🟨 **EX** | Performs ALU operations, branch comparison, target calculation, and forwarding selection |
| 🟧 **MEM** | Handles load and store operations through data memory |
| 🟥 **WB** | Writes ALU result, memory data, or return address back to the register file |

</div>

---

## Supported Instruction Subset

<div align="center">

| Type   | Instructions                            |
| ------ | --------------------------------------- |
| R-Type | `ADD`, `SUB`, `AND`, `OR`, `XOR`, `SLT` |
| I-Type | `ADDI`, `ORI`, `ANDI`, `LW`             |
| S-Type | `SW`                                    |
| B-Type | `BEQ`, `BNE`                            |
| J-Type | `JAL`                                   |

</div>

---

## Implementation Highlights

- Single-cycle RV32I processor
- 5-stage pipelined RV32I processor
- Modular IF, ID, EX, MEM, and WB stages
- Dedicated pipeline registers
- ALU, register file, and immediate generator
- Instruction and data memory subsystem
- Data forwarding and load-use hazard handling
- Branch and jump flushing
- Program-level verification using `.mem` files
- Synthesized, placed and routed for a Zynq-7020 (Vivado, out of context): timing met at **~91 MHz** using about 3% of the LUTs

---

## 📂 Repository Structure

```text
Pipelined-RV32I-RISC-V-Processor/
│
├── docs/
│   ├── img/
│   │   └── fibonacci_waveform.png
│   │
│   ├── fpga/
│   │   └── reports/          # Vivado OOC reports (timing, utilization, power, ...)
│   │
│   ├── architecture.md
│   ├── instruction_set.md
│   ├── pipeline_design.md
│   ├── hazards.md
│   └── verification.md
│
├── fpga/
│   └── ooc_timing.tcl        # Vivado out-of-context synthesis + implementation flow
│
├── programs/
│   ├── array_sum.mem
│   ├── fibonacci.mem
│   ├── forwarding_stress.mem
│   ├── gcd_subtraction.mem
│   └── max_array.mem
│
├── rtl/
│   │
│   ├── core/
│   │   ├── adder.v
│   │   ├── alu.v
│   │   ├── alu_control.v
│   │   ├── control_unit.v
│   │   ├── data_memory.v
│   │   ├── imm_gen.v
│   │   ├── instruction_memory.v
│   │   ├── mux2_32.v
│   │   ├── mux3_32.v
│   │   ├── program_counter.v
│   │   ├── register_file.v
│   │   ├── reset_sync.v
│   │   └── single_cycled_top.v
│   │
│   └── pipeline/
│       ├── pipelined_top.v
│       │
│       ├── stages/
│       │   ├── if_stage.v
│       │   ├── id_stage.v
│       │   ├── ex_stage.v
│       │   ├── mem_stage.v
│       │   └── wb_stage.v
│       │
│       ├── registers/
│       │   ├── if_id.v
│       │   ├── id_ex.v
│       │   ├── ex_mem.v
│       │   └── mem_wb.v
│       │
│       └── hazard/
│           ├── forwarding_unit.v
│           └── load_use_hazard_unit.v
│
├── tb/
│   │
│   ├── core/
│   │   ├── alu_tb.v
│   │   ├── control_unit_tb.v
│   │   ├── data_memory_tb.v
│   │   ├── imm_gen_tb.v
│   │   ├── instruction_memory_tb.v
│   │   ├── pipelined_top_tb.v
│   │   ├── pipelined_top_forwarding_tb.v
│   │   ├── pipelined_top_load_use_hazard_tb.v
│   │   ├── program_counter_tb.v
│   │   ├── register_file_tb.v
│   │   └── single_cycle_top_tb.v
│   │
│   └── programs/
│       ├── array_sum_tb.v
│       ├── fibonacci_pipelined_tb.v
│       ├── fibonacci_single_cycled_tb.v
│       ├── forwarding_stress_tb.v
│       ├── fpga_ports_tb.v
│       ├── gcd_subtraction_tb.v
│       └── max_array_tb.v
│
├── sim/
│   ├── lint_waivers.vlt
│   └── scripts/
│       ├── run_array_sum.sh
│       ├── run_fibonacci.sh
│       ├── run_forwarding_stress.sh
│       ├── run_fpga_ports.sh
│       ├── run_gcd_subtraction.sh
│       ├── run_lint.sh
│       └── run_max_array.sh
│
├── .gitignore
└── README.md
```

---

## RTL Organization

The RTL is divided into reusable core blocks and pipelined processor blocks.

<div align="center">

| Folder | Description |
|:---|:---|
| 📁 `rtl/core/` | Common datapath and control modules used by the processor |
| 📁 `rtl/pipeline/stages/` | The five pipeline stage modules |
| 📁 `rtl/pipeline/registers/` | IF/ID, ID/EX, EX/MEM, and MEM/WB pipeline registers |
| 📁 `rtl/pipeline/hazard/` | Forwarding and load-use hazard detection units |
| 📄 `rtl/pipeline/pipelined_top.v` | Top-level pipelined processor integration |

</div>


---

## 📚 Documentation

> [!NOTE]
> Detailed design explanations are available in the `docs/` folder.


<div align="center">

| Document | Purpose |
|:---|:---|
| 📘 [`docs/architecture.md`](docs/architecture.md) | Overall processor architecture and top-level datapath |
| 📗 [`docs/instruction_set.md`](docs/instruction_set.md) | Supported RV32I subset, instruction formats, opcode/funct mapping |
| 📙 [`docs/pipeline_design.md`](docs/pipeline_design.md) | Explanation of IF, ID, EX, MEM, WB stages and pipeline registers |
| 📕 [`docs/hazards.md`](docs/hazards.md) | Forwarding paths, load-use stall logic, branch/jump flushing |
| 📔 [`docs/verification.md`](docs/verification.md) | Testbench strategy, program tests, expected outputs, waveform debugging |
| 🖼️ [`docs/img/`](docs/img/) | Fibonacci simulation waveform |

</div>

---

## Datapath Summary

### Core Components

| Module                   | Description                                                        |
| ------------------------ | ------------------------------------------------------------------ |
| `program_counter.v`      | Holds the current instruction address                              |
| `instruction_memory.v`   | Stores program instructions loaded from `.mem` files               |
| `register_file.v`        | 32-register file with two read ports and one write port            |
| `reset_sync.v`           | 2-flip-flop reset synchronizer                                     |
| `imm_gen.v`              | Generates sign-extended immediates                                 |
| `control_unit.v`         | Generates main control signals from opcode                         |
| `alu_control.v`          | Generates ALU control signal using `ALUOp`, `funct3`, and `funct7` |
| `alu.v`                  | Performs arithmetic, logical, and comparison operations            |
| `data_memory.v`          | Handles word-level load and store operations                       |
| `mux2_32.v`, `mux3_32.v` | Datapath selection multiplexers                                    |

### Pipeline Components

| Module                   | Description                                            |
| ------------------------ | ------------------------------------------------------ |
| `if_stage.v`             | Fetches instruction and updates PC                     |
| `id_stage.v`             | Decodes instruction and reads register operands        |
| `ex_stage.v`             | Executes ALU operation and computes branch/jump target |
| `mem_stage.v`            | Accesses data memory                                   |
| `wb_stage.v`             | Selects final write-back data                          |
| `if_id.v`                | Pipeline register between IF and ID                    |
| `id_ex.v`                | Pipeline register between ID and EX                    |
| `ex_mem.v`               | Pipeline register between EX and MEM                   |
| `mem_wb.v`               | Pipeline register between MEM and WB                   |
| `forwarding_unit.v`      | Resolves ALU-to-ALU RAW hazards                        |
| `load_use_hazard_unit.v` | Detects load-use hazards and inserts one-cycle stall   |

---


## 🚧 Pipeline Hazard Handling

A pipelined processor must handle cases where instructions overlap and depend on each other. This design includes both **forwarding** and **stalling** mechanisms.

### 🔁 Data Forwarding

Forwarding is used when an instruction needs a value that has already been computed by an older instruction but has not yet reached the register file.

```text
EX/MEM  →  EX
MEM/WB  →  EX
WB      →  ID
```

This allows back-to-back dependent arithmetic instructions to execute correctly without unnecessary stalls.

### ⏸️ Load-Use Hazard Stall

A load-use hazard occurs when an instruction immediately after `LW` depends on the loaded data.

```asm
lw   x1, 0(x2)
add  x3, x1, x4
```

Since load data becomes available only after the memory stage, the processor inserts one bubble by holding the PC and IF/ID register while flushing the ID/EX control signals.

### 🌊 Branch and Jump Flush

For `BEQ`, `BNE`, and `JAL`, the processor flushes wrong-path instructions after a taken branch or jump. This prevents incorrectly fetched instructions from updating architectural state.

---

## 💾 Memory Model

The processor uses separate instruction and data memories.

| Memory             | Usage                                                         |
| ------------------ | ------------------------------------------------------------- |
| Instruction Memory | Stores 32-bit instructions loaded from `.mem` files           |
| Data Memory        | Stores 32-bit data values used by load and store instructions |

Data memory is word-indexed internally using:

```verilog
memory[addr[9:2]]
```

Each memory holds 256 words, so addresses wrap every 1024 bytes. A byte address maps to a word location as follows:

```text
Address 40  -> memory[10]
Address 100 -> memory[25]
Address 104 -> memory[26]
```

<sub>This is useful while writing program testbenches and checking final memory outputs.

---


## ✅ Verification

The processor is verified through individual module tests, top-level processor tests, hazard-specific tests, and full program execution using `.mem` files.

| Verification Area | Test Coverage                                                                          | Status |
| ----------------- | -------------------------------------------------------------------------------------- | ------ |
| Core modules      | ALU, control unit, register file, immediate generator, instruction memory, data memory | PASS   |
| Single-cycle CPU  | End-to-end instruction execution on the single-cycle processor                         | PASS   |
| Pipelined CPU     | Stage connection, pipeline register propagation, PC update, and write-back correctness | PASS   |
| Forwarding        | Back-to-back RAW dependencies and forwarding paths                                     | PASS   |
| Load-use hazard   | Stall and bubble insertion after `LW`                                                  | PASS   |
| Branch / Jump     | Taken branch and jump flushing                                                         | PASS   |
| Program execution | Complete `.mem` programs running on the pipelined processor                            | PASS   |
| FPGA ports        | All programs loaded, run and read back through the top-level ports only                | PASS   |

<div align="center">

</div>

---

## Program Tests

<div align="center">

| Program                 | What it verifies                                          |
| ----------------------- | --------------------------------------------------------- |
| `fibonacci.mem`         | Loop execution, arithmetic, memory access, branch control |
| `array_sum.mem`         | Array traversal, repeated loads, accumulation             |
| `gcd_subtraction.mem`   | Branch-heavy loop execution                               |
| `max_array.mem`         | Comparisons, memory reads, conditional updates            |
| `forwarding_stress.mem` | Back-to-back dependencies and forwarding paths            |

</div>

## Simulated CPI

These cycle counts come from the core's own `cycle_count` and `instret_count` outputs in simulation (`run_fpga_ports.sh`). The final `jal x0, 0` is included.

<div align="center">

| Program | Cycles | Instructions | CPI |
|:---|---:|---:|---:|
| `fibonacci.mem` (N = 7) | 69 | 49 | 1.41 |
| `fibonacci.mem` (N = 10) | 93 | 67 | 1.39 |
| `array_sum.mem` | 49 | 32 | 1.53 |
| `gcd_subtraction.mem` | 43 | 26 | 1.65 |
| `max_array.mem` | 53 | 33 | 1.61 |
| `forwarding_stress.mem` | 17 | 13 | 1.31 |

</div>

Filling the pipeline costs 4 cycles per run, each taken branch or jump costs 2, and each load-use stall costs 1.

## Fibonacci Program Verification

The Fibonacci program was executed on the pipelined RV32I processor and verified using GTKWave.

<p align="center">
  <img src="docs/img/fibonacci_waveform.png" width="900">
</p>

<p align="center">
  <em>Figure: Fibonacci program execution waveform with input N = 7.</em>
</p>

---

## 🔌 FPGA Implementation (Vivado)

The pipelined core (`pipelined_top`) was synthesized, placed and routed **out of context** (no I/O pins, no AXI wrapper) with Vivado 2025.2, targeting the **Zynq-7020 (`xc7z020clg400-1`)**. The flow is scripted in [`fpga/ooc_timing.tcl`](fpga/ooc_timing.tcl), and the reports are in [`docs/fpga/reports/`](docs/fpga/reports/).

### Summary

<div align="center">

| Metric | Result |
|:---|:---|
| Target device | Zynq-7020, `xc7z020clg400-1` (speed grade -1) |
| Implementation clock | **11.0 ns (90.9 MHz)** |
| Timing | ✅ **All constraints met**, 0 failing endpoints out of 6930 |
| Worst setup slack (WNS) | +0.125 ns |
| Worst hold slack (WHS) | +0.047 ns |
| Worst pulse width slack | +4.250 ns |
| Estimated Fmax | **~91.9 MHz** (1000 / (11.0 − 0.125)) |
| Routing | 2408 / 2408 nets fully routed, 0 routing errors |
| Total on-chip power | 0.138 W (0.035 W dynamic + 0.103 W device static) |
| Junction temperature | 26.6 °C |

</div>

### Resource Utilization

The core uses about 3% of the device. It uses no block RAM, DSP slices or clocking resources.

<div align="center">

| Resource | Used | Available | Util% |
|:---|---:|---:|---:|
| Slice LUTs | 1646 | 53200 | 3.09 |
| ├─ LUT as logic | 1390 | 53200 | 2.61 |
| └─ LUT as distributed RAM | 256 | 17400 | 1.47 |
| Slice registers (flip-flops) | 1575 | 106400 | 1.48 |
| F7 / F8 muxes | 512 / 192 | 26600 / 13300 | 1.92 / 1.44 |
| Occupied slices | 916 | 13300 | 6.89 |
| Block RAM | 0 | 140 | 0.00 |
| DSP | 0 | 220 | 0.00 |

</div>

**Utilization by module:**

<div align="center">

| Module | LUTs | LUTRAM | FFs | Notes |
|:---|---:|---:|---:|:---|
| `register_file` (in ID) | 864 | 0 | 992 | Largest block: 31 × 32-bit registers built from flip-flops, read through LUT/F7/F8 mux trees |
| `id_ex` | 224 | 0 | 175 | Widest pipeline register |
| `instruction_memory` (in IF) | 145 | 128 | 0 | 256 × 32-bit, mapped to distributed RAM |
| `data_memory` (in MEM) | 128 | 128 | 0 | 256 × 32-bit, mapped to distributed RAM |
| `mem_wb` | 122 | 0 | 106 | |
| `ex_mem` | 42 | 0 | 107 | |
| `if_id` | 27 | 0 | 96 | |
| top-level glue | 3 | 0 | 65 | Reset sync, `halted`, cycle and instret counters |

</div>

> The register file accounts for about **52% of the LUTs** and **63% of the flip-flops**.

### Critical Path

The worst setup paths (slack +0.125 ns, data path 10.49 ns, 13 to 15 logic levels) run through the EX stage and end on the pipeline register enables:

```text
EX/MEM.rd  →  forwarding unit compare  →  ALU operand mux  →  ALU adder (CARRY4 chain)
          →  branch decision / PC select  →  flush/stall enable (fanout 166)  →  ID/EX.CE, IF/ID.CE
```

- About **73% of the delay is routing** and 27% is logic. The final enable net has a fanout of 166.
- Forwarding, the ALU and branch resolution all fit in one EX cycle. This is the path to shorten to raise Fmax, for example by registering the branch decision or replicating the high-fanout flush/stall enable.
- The logic-level distribution (top 1000 paths) has many endpoints at 12 to 16 levels, which shows that EX-stage logic sets the clock rate.

### Running the OOC Flow

From a working folder **outside** the repository, in the Vivado Tcl console:

```tcl
source <repo>/fpga/ooc_timing.tcl
run_ooc 11                               ;# one run at an 11 ns clock
foreach p {10.5 10.0 9.5} { run_ooc $p } ;# period sweep
```

Each run writes its reports to `docs/fpga/core_ooc/<period>ns/` and adds a row (WNS, WHS, Fmax, LUTs, FFs, worst path) to `docs/fpga/core_ooc/summary.csv`.

---

## 🚀 Running the Project

### Requirements

| Tool           | Purpose                             |
| -------------- | ----------------------------------- |
| Icarus Verilog | Compile and run Verilog simulations |
| GTKWave        | View generated VCD waveforms        |
| Verilator      | Lint the RTL (`run_lint.sh` only)   |
| Bash           | Run simulation scripts              |

Install on Ubuntu or WSL:

```bash
sudo apt update
sudo apt install iverilog gtkwave verilator
```

Clone the repository:

```bash
git clone https://github.com/Maanas-Khatokar-N/Pipelined-RV32I-RISC-V-Processor.git
cd Pipelined-RV32I-RISC-V-Processor
```

Give execute permission to the scripts:

```bash
chmod +x sim/scripts/*.sh
```

### ▶️ Run Program Tests

| Test               | Command                                  |
| ------------------ | ---------------------------------------- |
| Fibonacci          | `./sim/scripts/run_fibonacci.sh`         |
| Array Sum          | `./sim/scripts/run_array_sum.sh`         |
| GCD by Subtraction | `./sim/scripts/run_gcd_subtraction.sh`   |
| Maximum in Array   | `./sim/scripts/run_max_array.sh`         |
| Forwarding Stress  | `./sim/scripts/run_forwarding_stress.sh` |
| FPGA Ports and CPI | `./sim/scripts/run_fpga_ports.sh`        |
| Verilator Lint     | `./sim/scripts/run_lint.sh`              |

Each test script compiles the RTL, runs the corresponding testbench, and prints the verification result in the terminal. The lint script checks the RTL without running a simulation.

<details>
<summary><b>🧫 Run Core Testbenches Manually</b></summary>
<br/>

To run a testbench from `tb/core/`, use:

```bash
iverilog -o sim/build/<test_name>.vvp \
rtl/core/*.v \
rtl/pipeline/hazard/*.v \
rtl/pipeline/registers/*.v \
rtl/pipeline/stages/*.v \
rtl/pipeline/*.v \
tb/core/<testbench_name>.v

vvp sim/build/<test_name>.vvp
```

</details>

<details>
<summary><b>🧫 Run Any Program Testbench Manually</b></summary>
<br/>

To run any testbench from `tb/programs/`, use:

```bash
iverilog -o sim/build/<program_test>.vvp \
rtl/core/*.v \
rtl/pipeline/hazard/*.v \
rtl/pipeline/registers/*.v \
rtl/pipeline/stages/*.v \
rtl/pipeline/*.v \
tb/programs/<program_testbench>.v

vvp sim/build/<program_test>.vvp
```

</details>

---


## Future Improvements

| Improvement                                 | Purpose                                                 |
| ------------------------------------------- | ------------------------------------------------------- |
| Add remaining RV32I instructions            | Increase ISA completeness                               |
| Add RV32M multiplication/division extension | Support hardware multiply and divide operations         |
| Add `JALR` support                          | Improve control-flow capability                         |
| Add shift instructions                      | Support more arithmetic/logical programs                |
| Add branch prediction                       | Reduce control hazard penalties and improve performance |

---

<div align="center">

### Built to see how every instruction moves through the pipeline, one clock cycle at a time.

</div>
