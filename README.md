# Parameterized Verilog ALU for the DE1-SoC

A parameterized combinational arithmetic logic unit (ALU) implemented in Verilog for the Terasic DE1-SoC FPGA board (Intel/Altera Cyclone V `5CSEMA5F31C6`). Switches select the operands and the operation, push-buttons select the operation set, six seven-segment displays show decimal values, and an LED indicates arithmetic errors.

The design is built with **Quartus Prime Lite Edition 18.1** and simulated with **ModelSim Intel FPGA Edition**. It has been compiled, programmed to a real DE1-SoC board, and verified in hardware.

## Features

- Configurable operand width, result width and alternative-selection width
- Four main operations and four alternative operations
- Optional alternative-operation logic and arithmetic error indication
- Binary-to-BCD conversion using the Double Dabble algorithm
- Decimal display of both operands and the result on six seven-segment displays
- Random-stimulus testbench for waveform inspection
- Portable ModelSim script with no machine-specific paths
- Recorded hardware demonstration on the DE1-SoC

## ALU Operations

Operands `a` and `b` are unsigned. Alternative operations are selected when `ALT_EN` is enabled and **every bit of `alt` is `1`** (reduction AND `&alt = 1`).

| `op` | Main operation | Alternative operation |
|------|----------------|-----------------------|
| `00` | `a % b` | `(2 * a) % b` |
| `01` | `a * b` | `a * b - 3` |
| `10` | `a ^ b` | `a ^ ~b` |
| `11` | `~(a & b)` | `~(~a & b)` |

`%` is the remainder operator; `^`, `&` and `~` are bitwise operators. The result is stored in the `RESULT_WIDTH`-bit output `s`.

## Parameters

| Parameter | Description | Default |
|-----------|-------------|---------|
| `DATA_WIDTH` | Operand width | `8` |
| `RESULT_WIDTH` | Result width | `DATA_WIDTH` |
| `ALT_WIDTH` | Alternative-selection input width | `4` |
| `ALT_EN` | Enable alternative operations | `1` |
| `OVERFLOW_EN` | Enable arithmetic error indication | `0` |

The `board_top` module uses `DATA_WIDTH = 4`, `RESULT_WIDTH = 6`, `ALT_WIDTH = 4`, `ALT_EN = 1`, and `OVERFLOW_EN = 1`. On the board each operand ranges from **0 to 15**, and the result bus holds unsigned values from **0 to 63**.

## Board Controls and Displays

The Verilog ports use lowercase names (`sw`, `key`, `hex0`…`hex5`, `ledr0`); the table lists the board labels.

| Board signal | Function |
|--------------|----------|
| `SW[7:4]` | Operand A |
| `SW[3:0]` | Operand B |
| `SW[9:8]` | Operation code `op` |
| `KEY[3:0]` | Alternative-operation selection inputs `alt` |
| `HEX5`, `HEX4` | Operand A: tens and units |
| `HEX3`, `HEX2` | Operand B: tens and units |
| `HEX1`, `HEX0` | Result: tens and units |
| `LEDR0` | Arithmetic error flag (`overflow`) |

All four push-buttons are **active-low**: a released button reads `1`, and a pressed button reads `0`.

- **All buttons released:** `alt = 4'b1111` → alternative operations are selected.
- **Any button pressed:** at least one `alt` bit is `0` → main operations are selected.

Only `LEDR0` is connected by this design; the other LEDs are not top-level outputs.

## Arithmetic Errors and Result Width

When `OVERFLOW_EN = 1`, the `overflow` output indicates:

- A zero divisor for either remainder operation.
- A multiplication result above the maximum value of `s`.
- An alternative multiplication result outside the unsigned result range, including a negative result from `a * b - 3`.

The result is **not saturated**: excess high bits are discarded, and a negative arithmetic result wraps to the output width. The displays show the value stored in `s`.

Examples for the board's six-bit result:

| Operation | Mathematical result | Displayed result | Error flag |
|-----------|---------------------|------------------|------------|
| Main: `10 * 10` | `100` | `36` | `1` |
| Alternative: `10 * 10 - 3` | `97` | `33` | `1` |
| Alternative: `5 * 13 - 3` | `62` | `62` | `0` |
| Alternative: `1 * 2 - 3` | `-1` | `63` | `1` |

For a zero divisor the result is undefined; the error LED identifies this condition. Bitwise operations clear the error flag. When `OVERFLOW_EN = 0`, the flag is always `0`.

### Multiplication Width Fix

The overflow calculation uses `(a + 0) * b` to evaluate the product in a wider expression before comparing it with the result limit. The unsized literal `0` introduces a width of at least 32 bits; it does **not** simply add one extra result bit. This prevents premature truncation for the operand widths used in this lab.

For alternative multiplication, the upper-limit check uses the final expression `(a + 0) * b - 3`. Checking only the product would incorrectly flag `5 * 13 - 3 = 62` as an overflow for a six-bit output. A separate check detects products below `3`, which would produce an unsigned underflow after subtraction.

This width workaround is intended for the lab configurations. Wider parameter values require a review of intermediate arithmetic widths.

## Decimal Display

Three `bin2bcd` instances convert operand A, operand B and the result into two BCD digits each (input widths 4, 4 and 6 bits). Double Dabble processes the binary input from its most significant bit: before each one-bit left shift it adds `3` to every BCD digit that is at least `5`, then inserts the next input bit.

The eight-bit BCD output contains two four-bit decimal digits: tens in `[7:4]` and units in `[3:0]`. Six `bcd2sev` instances convert these digits into active-low seven-segment patterns with bit order `{g, f, e, d, c, b, a}`. Two BCD digits represent values from 0 to 99, covering both operands and the six-bit result.

## Repository Layout

```text
.
├── lab2.v                          # Parameterized combinational ALU
├── board_top.v                     # Board integration, FPGA top-level module
├── bin2bcd.v                       # Binary-to-BCD converter (Double Dabble)
├── bcd2sev.v                       # BCD-to-seven-segment decoder
├── test.v                          # ALU stimulus testbench
├── top.v                           # Earlier laboratory wrapper (unused by board_top)
├── lab2.qpf                        # Quartus Prime project
├── lab2.qsf                        # Project settings and DE1-SoC pin assignments
├── lab2_run_msim_rtl_verilog.do    # Portable ModelSim script (no hard-coded paths)
├── Operations sheet.xlsx           # Operation table for variant 3
├── fpga_alu_demo.MOV               # Hardware demonstration video on DE1-SoC
├── screenshots/                    # RTL schematics, resource report, ModelSim waveforms
└── report/                         # Full lab report (DOCX + PDF, Russian)
```

## Simulation

The `test` module instantiates the ALU with eight-bit operands and results, enables alternative operations and error indication, and generates five random operand pairs. For each pair it tests all four main operations followed by all four alternative operations. The operation interval is **2 ns**; each operand pair remains unchanged for **16 ns**, for a total stimulus time of **80 ns**. `test.v` provides stimulus for waveform inspection and does not contain automatic result assertions.

From the repository root, run in the ModelSim console:

```tcl
do lab2_run_msim_rtl_verilog.do
```

The script uses only repository-relative paths, compiles `lab2.v` and `test.v`, opens `work.test`, adds all testbench signals recursively and runs the simulation. To run the same simulation manually:

```tcl
vlib work
vlog lab2.v test.v
vsim work.test
add wave -r sim:/test/*
run -all
```

Alternatively, run the stimulus with Icarus Verilog:

```sh
iverilog -g2001 -s test -o test.vvp lab2.v test.v
vvp test.vvp
```

## Final RTL Review

Automated checks of the RTL passed in Icarus Verilog:

- **16,384 board configurations:** all four-bit operand pairs, four operation codes and all 16 button patterns; result, error flag and six display outputs checked.
- **524,288 ALU configurations:** all eight-bit operand pairs, four operation codes and both operation sets with error indication enabled.

For zero divisors these checks verified the error flag without requiring a defined remainder result.

## Building and Programming

1. Open `lab2.qpf` in Quartus Prime Lite Edition 18.1.
2. Confirm the FPGA device is `5CSEMA5F31C6` and the top-level entity is `board_top`.
3. The project includes `lab2.v`, `board_top.v`, `bin2bcd.v` and `bcd2sev.v`; `test.v` and `top.v` are used for simulation/reference only.
4. Check the pin assignments in `lab2.qsf` (signal names are case-sensitive).
5. Run **Start Compilation** (Analysis & Synthesis, Fitter, Assembler).
6. Connect the board by USB and open **Tools → Programmer**.
7. Select the **USB-Blaster** hardware and add the generated `output_files/lab2.sof` file.
8. Enable **Program/Configure** and click **Start**.

Recompile after changing the RTL to ensure the programmed `.sof` corresponds to the current source files.

## Synthesis Results

For the board configuration (`board_top`, `5CSEMA5F31C6`), the Quartus fitter reports:

| Resource | Usage |
|----------|-------|
| Logic utilization (ALMs) | 64 / 32,070 (< 1 %) |
| Registers | 0 |
| Pins | 57 / 457 (12 %) |
| DSP blocks | 1 / 87 (1 %) |

Resource usage for several ALU parameter configurations (`DATA_WIDTH = 8`, `ALT_EN` and `OVERFLOW_EN` combinations) is summarized in the full lab report.

## Hardware Demonstration

[Download the hardware demonstration video (`fpga_alu_demo.MOV`)](fpga_alu_demo.MOV), recorded on the DE1-SoC board.

## Documentation and Screenshots

- [Full lab report (PDF)](<report/Отчет по 2 ЛР.pdf>)
- [Full lab report (DOCX)](<report/Отчет по 2 ЛР.docx>)

The report contains the variant 3 operation table, complete source code, RTL schematics for different parameter configurations, ModelSim waveforms, the resource table and the board test results table. The `screenshots/` folder includes the Quartus RTL Viewer schematics, compilation report and ModelSim waveforms.

## Skills Demonstrated

- Parameterized combinational RTL design in Verilog
- Bitwise, reduction, arithmetic and comparison operators
- Handling truncation, overflow and unsigned underflow in fixed-width arithmetic
- Double Dabble binary-to-BCD conversion and seven-segment decoding
- ModelSim testbench development and waveform analysis
- Quartus synthesis, fitter, pin planning and board programming
- Hardware verification on the DE1-SoC board
