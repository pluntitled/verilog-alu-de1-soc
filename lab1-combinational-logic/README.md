# Lab 1 — Combinational Logic Device on the DE1-SoC

A purely combinational Verilog device that implements three Boolean functions of five variables for **two independent sets of switches** and displays every result as digit `0` or `1` on a seven-segment display. Developed for the Terasic DE1-SoC board (Intel Cyclone V `5CSEMA5F31C6`) and verified in ModelSim and on hardware.

## Implemented Functions (Variant 3)

Inputs are `x[4:0]`; each function block receives `SW[4:0]` for the first instance and `SW[9:5]` for the second instance.

| Output | Function |
|--------|----------|
| `F1` | `¬( ¬(x0 · x3 · x4) ∨ (x1 · x2) )` |
| `F2` | `x0 · ¬( (x1 ∨ ¬x2) · (¬x3 ∨ x4) )` |
| `F3` | `¬( (¬x0 · x1 · x3) ∨ (x0 · ¬(x2 · x4)) )` |

## Architecture

```text
sw[9:0] ──┬── sw[4:0] ──> f1 ──> bin_hex ──> hex0[6:0]
          │            ├─> f2 ──> bin_hex ──> hex2[6:0]
          │            └─> f3 ──> bin_hex ──> hex4[6:0]
          │
          ├── sw[9:5] ──> f1 ──> bin_hex ──> hex1[6:0]
          │            ├─> f2 ──> bin_hex ──> hex3[6:0]
          │            └─> f3 ──> bin_hex ──> hex5[6:0]
          │
          └──────────────────────────────────> ledr[9:0]
```

| Module | File | Purpose |
|--------|------|---------|
| `lab1` | `src/lab1.v` | Top-level module: instantiates two copies of each function and six display decoders |
| `f1`, `f2`, `f3` | `src/f1.v`, `src/f2.v`, `src/f3.v` | The three combinational functions (one continuous assignment each) |
| `bin_hex` | `src/bin_hex.v` | Converts a 1-bit result to a seven-segment code: logic `0` → `7'b1000000` (digit 0), logic `1` → `7'b1111001` (digit 1) |
| `test` | `src/test.v` | Non-synthesizable ModelSim testbench that sweeps all 1024 switch combinations |

`ledr[9:0]` is connected directly to `sw[9:0]`, so the red LEDs mirror the switch positions.

## Simulation

The testbench applies `sw = 10'd0` and then uses `repeat (1023)` with `#1` and `sw = sw + 10'd1`, covering every input combination from `0` to `1023` (total 1024 values). Internal signals `f1_inst1`, `f1_inst2`, `f2_inst1`, `f2_inst2`, `f3_inst1` and `f3_inst2` are exposed for waveform inspection.

Run in ModelSim from this directory:

```tcl
vlib work
vlog src/bin_hex.v src/f1.v src/f2.v src/f3.v src/lab1.v src/test.v
vsim work.test
add wave -r sim:/test/*
run -all
```

## Synthesis Results

Synthesis for `5CSEMA5F31C6` in Quartus Prime Lite 18.1:

| Resource | Value |
|----------|-------|
| Logic utilization (ALMs) | **5** |
| Registers | **0** |
| Pins | **62** |

A screenshot of the compilation summary is available in [`screenshots/compilation_report.png`](screenshots/compilation_report.png).

## Folder Contents

```text
lab1-combinational-logic/
├── README.md
├── src/
│   ├── bin_hex.v
│   ├── f1.v
│   ├── f2.v
│   ├── f3.v
│   ├── lab1.v
│   └── test.v
├── report/
│   ├── Отчет по 1 ЛР.docx
│   └── Отчет по 1 ЛР.pdf
└── screenshots/
    ├── compilation_report.png
    ├── modelsim_waveforms.png
    ├── rtl_top_level_collapsed.png
    └── rtl_top_level_expanded.png
```

## Screenshots

| Preview | Description |
|---------|-------------|
| `screenshots/rtl_top_level_collapsed.png` | Quartus RTL Viewer — top-level structure |
| `screenshots/rtl_top_level_expanded.png` | Quartus RTL Viewer — expanded ALU/function blocks and display decoders |
| `screenshots/compilation_report.png` | Quartus compilation report (resource usage) |
| `screenshots/modelsim_waveforms.png` | ModelSim waveforms for the 1024-combination sweep |

## Building for the Board

No Quartus project file is shipped for this lab. To rebuild it, create a Quartus Prime project for `5CSEMA5F31C6`, add the five synthesizable files from `src/` (`bin_hex.v`, `f1.v`, `f2.v`, `f3.v`, `lab1.v`), set `lab1` as the top-level entity, and assign the DE1-SoC pins:

- `sw[9:0]` → `SW[9:0]`
- `ledr[9:0]` → `LEDR[9:0]`
- `hex0…hex5[6:0]` → `HEX0…HEX5[6:0]`

Then compile and program the board with the generated `.sof` file.

## Documentation

The complete university lab report (in Russian) is included as both DOCX and PDF:

- [`report/Отчет по 1 ЛР.docx`](report/Отчет%20по%201%20ЛР.docx)
- [`report/Отчет по 1 ЛР.pdf`](report/Отчет%20по%201%20ЛР.pdf)

The report contains the variant assignment, logical functions, full source code, synthesis resource summary, RTL screenshots, ModelSim waveforms, results tables and conclusions.
