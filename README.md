# FPGA Digital Design Portfolio — Intel DE1-SoC (Cyclone V)

A collection of Verilog projects targeting the **Terasic DE1-SoC** FPGA board (Intel/Altera Cyclone V `5CSEMA5F31C6`), developed with **Quartus Prime Lite Edition 18.1** and **ModelSim Intel FPGA Edition**. Each project covers the full flow: RTL design, IP integration, functional simulation, synthesis and place-and-route, pin assignment, and hardware verification on the board.

> The repository was originally created for the parameterized ALU project (Lab 2). It now hosts all three DE1-SoC laboratory projects as a single FPGA / digital-design portfolio.

## Projects at a Glance

| # | Project | Focus | Folder / Entry point |
|---|---------|-------|----------------------|
| 1 | **Combinational Logic Device** | Multi-level logic functions, hierarchical modules, seven-segment encoding, ModelSim testbench | [`lab1-combinational-logic/`](lab1-combinational-logic/README.md) |
| 2 | **Parameterized Combinational ALU** | Parameterized RTL, arithmetic/bitwise operations, alternative operation set, overflow detection, BCD and seven-segment output | Root files — `lab2.v`, `board_top.v` |
| 3 | **Fixed-Point Function Generator** | Sequential logic, clock divider, counter, fixed-point conversion, `ALTFP_ATAN` IP core, timing analysis | [`lab3-function-generator/`](lab3-function-generator/README.md) |

## Repository Layout

```text
.
├── lab1-combinational-logic/          # Lab 1: combinational logic device
│   ├── README.md
│   ├── src/                           # bin_hex.v, f1.v, f2.v, f3.v, lab1.v, test.v
│   ├── report/                        # Full lab report (DOCX + PDF)
│   └── screenshots/                   # RTL schematics, synthesis report, waveforms
├── lab3-function-generator/           # Lab 3: fixed-point atan() generator
│   ├── README.md
│   ├── quartus/                       # Quartus project, RTL sources and IP cores
│   ├── report/                        # Full lab report (DOCX + PDF)
│   └── screenshots/                   # RTL schematic, resources, Fmax, waveforms
├── report/                            # Lab 2 full report (DOCX + PDF)
├── lab2.v                             # Lab 2: parameterized ALU
├── board_top.v                        # Lab 2: board-level top module
├── bin2bcd.v, bcd2sev.v               # Lab 2: display conversion modules
├── test.v                             # Lab 2: testbench
├── lab2.qpf, lab2.qsf                 # Lab 2: Quartus project and pin assignments
├── lab2_run_msim_rtl_verilog.do       # Lab 2: portable ModelSim script
├── fpga_alu_demo.MOV                  # Lab 2: hardware demonstration video
└── .gitignore
```

## Project 1 — Combinational Logic Device (Lab 1)

A purely combinational device that evaluates three Boolean functions of five variables for two independent 5-bit input groups and shows each result on a seven-segment display.

**Variant 3 functions:**

- `F1 = NOT( NOT(x0 · x3 · x4) OR (x1 · x2) )`
- `F2 = x0 · NOT( (x1 OR NOT x2) · (NOT x3 OR x4) )`
- `F3 = NOT( NOT x0 · x1 · x3 OR x0 · NOT(x2 · x4) )`

**Implementation:**

- `lab1` is the top-level module. It instantiates two copies of each function block (`f1`, `f2`, `f3`): the first copy uses switches `SW[4:0]`, the second uses `SW[9:5]`.
- Six `bin_hex` blocks convert each 1-bit result into a seven-segment code (digit `0` for logic 0, digit `1` for logic 1) and drive `HEX0`…`HEX5`.
- `LEDR[9:0]` mirrors the switch state.
- `test` sweeps all 1024 input combinations in ModelSim.

**Results:**

- Simulation: all 1024 input combinations verified against the expected truth tables.
- Synthesis on `5CSEMA5F31C6`: **5 ALMs, 0 registers, 62 pins**.

**Documentation:** [`lab1-combinational-logic/README.md`](lab1-combinational-logic/README.md) · [Report (PDF)](<lab1-combinational-logic/report/Отчет по 1 ЛР.pdf>) · [Report (DOCX)](<lab1-combinational-logic/report/Отчет по 1 ЛР.docx>)

## Project 2 — Parameterized Combinational ALU (Lab 2)

A parameterized combinational arithmetic logic unit with four main operations and four alternative operations. On the board, switches select operands and the operation, push-buttons select the operation set, six seven-segment displays show decimal values, and an LED indicates arithmetic errors.

**Operations** (alternative operations are selected when `ALT_EN = 1` and every bit of `alt` is `1`, i.e. `&alt`):

| `op` | Main operation | Alternative operation |
|------|----------------|-----------------------|
| `00` | `a % b` | `(2 * a) % b` |
| `01` | `a * b` | `a * b - 3` |
| `10` | `a ^ b` | `a ^ ~b` |
| `11` | `~(a & b)` | `~(~a & b)` |

**Parameters:**

| Parameter | Description | Default |
|-----------|-------------|---------|
| `DATA_WIDTH` | Operand width | `8` |
| `RESULT_WIDTH` | Result width | `DATA_WIDTH` |
| `ALT_WIDTH` | Alternative-selection input width | `4` |
| `ALT_EN` | Enable alternative operations | `1` |
| `OVERFLOW_EN` | Enable arithmetic error indication | `0` |

**Board configuration (`board_top`):** `DATA_WIDTH = 4`, `RESULT_WIDTH = 6`, `ALT_WIDTH = 4`, `ALT_EN = 1`, `OVERFLOW_EN = 1`.

| Board signal | Function |
|--------------|----------|
| `SW[7:4]` | Operand A |
| `SW[3:0]` | Operand B |
| `SW[9:8]` | Operation code |
| `KEY[3:0]` | Alternative-operation selection inputs (active-low: released = `1`, pressed = `0`) |
| `HEX5`, `HEX4` | Operand A: tens and units |
| `HEX3`, `HEX2` | Operand B: tens and units |
| `HEX1`, `HEX0` | Result: tens and units |
| `LEDR0` | Arithmetic error flag |

- `bin2bcd` converts binary values to two BCD digits using the Double Dabble algorithm.
- `bcd2sev` converts each BCD digit to an active-low seven-segment pattern.
- When `OVERFLOW_EN = 1`, `overflow` flags a zero divisor for remainder operations, a multiplication result above the maximum value of `s`, or an alternative multiplication result outside the unsigned result range. Results are truncated to `RESULT_WIDTH`, not saturated.
- The testbench `test.v` applies five random operand pairs and all four operation codes for both operation sets.

**Results:**

- Simulation in ModelSim: all operation codes and both operation sets verified; all board display outputs checked.
- Synthesis on `5CSEMA5F31C6` (`board_top`): **64 / 32,070 ALMs (< 1 %), 0 registers, 57 / 457 pins (12 %), 1 DSP block** — see the compilation report screenshot in [`screenshots/`](screenshots/), and resource results for several ALU parameter configurations in the full report.
- Hardware demonstration: [`fpga_alu_demo.MOV`](fpga_alu_demo.MOV).

**Simulation (portable script, ModelSim, run from the repository root):**

```tcl
do lab2_run_msim_rtl_verilog.do
```

Or manually:

```tcl
vlib work
vlog lab2.v test.v
vsim work.test
add wave -r sim:/test/*
run -all
```

**Building and programming:**

1. Open `lab2.qpf` in Quartus Prime Lite 18.1.
2. Confirm the device is `5CSEMA5F31C6` and the top-level entity is `board_top`.
3. Compile the project.
4. Connect the DE1-SoC board over USB, open **Tools → Programmer**, select `USB-Blaster`, add `output_files/lab2.sof`, enable **Program/Configure**, and click **Start**.

**Documentation:** [Report (PDF)](<report/Отчет по 2 ЛР.pdf>) · [Report (DOCX)](<report/Отчет по 2 ЛР.docx>)

## Project 3 — Fixed-Point Function Generator (Lab 3)

A simple digital function generator that evaluates `y = f(x)` for signed 10-bit fixed-point numbers in **3.7 format** (sign bit, 2 integer bits, 7 fractional bits; range −4.0 … +3.9921875, resolution 1/128). The generated function is the arctangent (**`ALTFP_ATAN`**).

**Variant 3 parameters:**

| Parameter | Value | Meaning |
|-----------|-------|---------|
| `START` | `0000000000` | Counter start value |
| `STOP` | `1000000000` | Counter stop value (512) |
| `T` | `32` | Clock division factor |
| `FUNC` | `ALTFP_ATAN` | Function being generated (`atan`) |

**Architecture:**

- `bcdcount` — 10-bit counter from `START` to `STOP`.
- `clk_div` — clock divider with `DIV = 32`.
- `register` — parameterized register with asynchronous active-low reset.
- `fixed_float` / `float_fixed` — `ALTFP_CONVERT` IP cores converting Q3.7 fixed point to/from single-precision floating point.
- `atan` — `ALTFP_ATAN` IP core evaluating the arctangent.
- `cast` — splits a Q3.7 number into sign, integer part and fractional part (BCD-ready digits).
- `bin2bcd` / `bcd2sev` / `mux` — decimal conversion, seven-segment decoding and display selection.
- `top` — test top-level generator used by the testbench.
- `main_top` — board top-level module for the DE1-SoC.

**Board controls and displays:** `CLOCK_50` is the 50 MHz system clock; `KEY0` resets the design; `KEY1` selects the computed result for display; `SW[9:0]` sets the input value in Q3.7 format; `LEDR0` indicates a negative value; `HEX5` shows the integer part and `HEX0`…`HEX4` show the fractional digits.

**Simulation and synthesis results:**

- 100,000 clock periods simulated in ModelSim; output waveform shown in analog format.
- Synthesis for `5CSEMA5F31C6` (`main_top`): **1,971 ALMs (6 %), 2,105 registers, 56 pins (12 %), 1,012 block memory bits, 2 RAM blocks, 16 DSP blocks (18 %)**.
- Maximum clock frequency (`clock_50`): **150.04 MHz at 0 °C**, **146.82 MHz at 85 °C**.

**Documentation:** [`lab3-function-generator/README.md`](lab3-function-generator/README.md) · [Report (PDF)](<lab3-function-generator/report/Отчет по 3 ЛР.pdf>) · [Report (DOCX)](<lab3-function-generator/report/Отчет по 3 ЛР.docx>)

## Tools and Environment

| Tool | Version / Role |
|------|----------------|
| Quartus Prime Lite Edition | 18.1 — synthesis, place-and-route, pin assignment, programming |
| ModelSim Intel FPGA Edition | Simulation and waveform analysis |
| Verilog HDL | RTL design and testbenches |
| Intel/Altera IP Catalog | `ALTFP_CONVERT`, `ALTFP_ATAN` (Lab 3) |
| Target board | Terasic DE1-SoC, Cyclone V `5CSEMA5F31C6` |

## How to Clone and Verify

```bash
git clone https://github.com/pluntitled/verilog-alu-de1-soc.git
cd verilog-alu-de1-soc
```

- **Lab 1:** compile `lab1-combinational-logic/src/*.v` in ModelSim (top module `test`) or create a Quartus project with `lab1` as the top-level entity and assign pins from the lab report.
- **Lab 2:** open `lab2.qpf`, build and program the board, or run the portable script `lab2_run_msim_rtl_verilog.do` from the repository root.
- **Lab 3:** open `lab3-function-generator/quartus/Lab3.qpf`; the project includes all generated IP files, so it compiles without regenerating IP cores.

## Reports and Screenshots

Each project includes its original university lab report (DOCX and PDF, in Russian) and the key screenshots: RTL schematics from the Quartus RTL Viewer, compilation/resource summaries, timing analysis reports, and ModelSim waveforms. The READMEs and code documentation are written in English.

## Skills Demonstrated

- Hierarchical, parameterized Verilog RTL design
- Combinational and sequential logic, counters, clock dividers, registers
- Bitwise, reduction, arithmetic and comparison operators
- Fixed-point and floating-point conversion, Altera IP core integration
- Testbench development, random stimulus, waveform analysis
- Quartus synthesis, fitter, pin planning, timing analysis
- Board bring-up and hardware verification on DE1-SoC
- Technical documentation in English and Russian
