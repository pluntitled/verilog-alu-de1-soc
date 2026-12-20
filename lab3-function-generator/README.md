# Lab 3 — Fixed-Point Function Generator on the DE1-SoC

A digital function generator written in Verilog for the Terasic DE1-SoC board (Intel Cyclone V `5CSEMA5F31C6`). It sweeps a 10-bit signed fixed-point argument in **Q3.7 format** (7 fractional bits), converts it to single-precision floating point, evaluates the **arctangent** with the Altera `ALTFP_ATAN` IP core, converts the result back to fixed point, and displays the values in decimal on the board's seven-segment indicators.

## Variant 3 Parameters

| Parameter | Value | Description |
|-----------|-------|-------------|
| `START` | `0000000000` | Counter start value (0) |
| `STOP` | `1000000000` | Counter stop value (512) |
| `T` | `32` | Clock divider ratio |
| `FUNC` | `ALTFP_ATAN` | Generated function (`atan`) |

**Number format:** signed 10-bit fixed point with 7 fractional bits (Q3.7 — sign bit, 2 integer magnitude bits and 7 fractional bits), representing values from −4.0 to +3.9921875 with a resolution of 1/128 = 0.0078125.

## Architecture

### Generator core (`top`)

```text
clk_top ──> clk_div (DIV = 32) ──> clk_wire (divided clock)
                │
                ├──> bcdcount (START = 0, STOP = 512) ──> fixed_float ──> register (32) ──> atan (ALTFP_ATAN) ──> register (32) ──> float_fixed ──> register (10) ──> data_out[9:0]
```

| Module | File | Description |
|--------|------|-------------|
| `bcdcount` | `quartus/bcdcount.v` | 10-bit counter cycling from `START` to `STOP` and wrapping back to `START` |
| `clk_div` | `quartus/clk_div.v` | Parameterized clock divider (`DIV = 32`), outputs a one-cycle pulse every `DIV` input clocks |
| `register` | `quartus/register.v` | Parameterized register bank with asynchronous active-low reset (`nrst`) |
| `fixed_float` | `quartus/fixed_float.qip` + generated files | `ALTFP_CONVERT` IP core: Q3.7 fixed point → single-precision float |
| `atan` | `quartus/atan.qip` + generated files | `ALTFP_ATAN` IP core: single-precision arctangent |
| `float_fixed` | `quartus/float_fixed.qip` + generated files | `ALTFP_CONVERT` IP core: single-precision float → Q3.7 fixed point |
| `top` | `quartus/top.v` | Generator top-level module used by the simulation testbench |
| `cast` | `quartus/cast.v` | Splits a Q3.7 value into sign, 3-bit integer part and 30-bit scaled fractional part |
| `bin2bcd` | `quartus/bin2bcd.v` | Double-Dabble binary-to-BCD converter (30-bit input, 38-bit BCD output) |
| `bcd2sev` | `quartus/bcd2sev.v` | BCD digit to active-low seven-segment decoder |
| `mux` | `quartus/mux.v` | 10-bit 2-to-1 multiplexer selecting input vs. computed result for display |
| `main_top` | `quartus/main_top.v` | Board top-level module: clock divider, registers, IP cores, display chain |
| `test` | `quartus/test.v` | Testbench: 100,000 clock periods, startup reset pulse |

The project uses Altera IP Catalog blocks generated for Quartus Prime 18.1 (`ALTFP_CONVERT` configured as fixed-to-float and float-to-fixed, and `ALTFP_ATAN`). The generated IP files are included in `quartus/`.

### Board top level (`main_top`)

| Port | Board signal | Function |
|------|--------------|----------|
| `clock_50` | `CLOCK_50` | 50 MHz system clock |
| `key0` | `KEY0` | Active-low reset for registers and clock divider |
| `key1` | `KEY1` | Display select: pressed shows the computed result, released shows the current input value |
| `sw[9:0]` | `SW[9:0]` | Input value in Q3.7 fixed-point format |
| `ledr0` | `LEDR0` | Sign flag of the displayed value (1 = negative) |
| `hex5[6:0]` | `HEX5` | Integer part of the displayed value |
| `hex0…hex4[6:0]` | `HEX0…HEX4` | Five fractional decimal digits (first fractional digit on `HEX4` … fifth on `HEX0`) |

## Simulation

Run in ModelSim from the `quartus/` directory:

```tcl
vlib work
vlog bcdcount.v clk_div.v register.v cast.v bin2bcd.v bcd2sev.v mux.v top.v test.v fixed_float.v float_fixed.v atan.v
vsim work.test
add wave -r sim:/test/*
run -all
```

The testbench generates 100,000 clock periods (`#10 clk = 1; #10 clk = 0;`) and applies a short active-low reset impulse on `nrst` at the start. In ModelSim, the output `data_out` can be displayed with **Format → Analog (automatic)** to view the generated waveform.

## Synthesis, Resources and Timing

Compiled for `5CSEMA5F31C6` with `main_top` as the top-level entity (Quartus Prime Lite 18.1):

| Resource | Usage |
|----------|-------|
| Logic utilization (ALMs) | **1,971 / 32,070 (6 %)** |
| Registers | **2,105** |
| Pins | **56 / 457 (12 %)** |
| Block memory bits | **1,012 / 4,065,280 (< 1 %)** |
| RAM blocks | **2 / 397 (< 1 %)** |
| DSP blocks | **16 / 87 (18 %)** |
| PLL / DLL | 0 / 6, 0 / 4 |

**Maximum clock frequency (Fmax) for `clock_50`:**

| Timing model | Fmax |
|--------------|------|
| Slow 1100 mV 0 °C | **150.04 MHz** |
| Slow 1100 mV 85 °C | **146.82 MHz** |

## Building and Programming

1. Open `quartus/Lab3.qpf` in Quartus Prime Lite Edition 18.1.
2. Confirm the device is `5CSEMA5F31C6` and the top-level entity is `main_top`.
3. All required sources and generated IP files are in `quartus/`; no IP regeneration is needed.
4. Run **Analysis & Synthesis**, **Fitter (Place & Route)** and **Assembler**.
5. Pin assignments are already defined in `Lab3.qsf` (switches, keys, LEDs, HEX displays and `CLOCK_50`).
6. Connect the DE1-SoC via USB-Blaster, open the **Programmer**, add `output_files/Lab3.sof`, enable **Program/Configure** and click **Start**.

## Testing on the Board

Set an input value with `SW[9:0]` (Q3.7 fixed point; sign = `SW[9]`, fractional bits = `SW[6:0]`). With `KEY1` released the displays show the current input; hold `KEY1` pressed to display the computed `atan` result. `KEY0` resets the internal registers.

The complete set of 10 input/output test pairs recorded on the board is in the lab report (Table 2).

## Folder Contents

```text
lab3-function-generator/
├── README.md
├── quartus/
│   ├── Lab3.qpf, Lab3.qsf             # Quartus project and pin assignments
│   ├── bcdcount.v, clk_div.v, register.v
│   ├── top.v, cast.v, mux.v, main_top.v, test.v
│   ├── bin2bcd.v, bcd2sev.v
│   ├── fixed_float.qip, fixed_float.v, fixed_float_*.v/.cmp/.inc/.bsf
│   ├── float_fixed.qip, float_fixed.v, float_fixed_*.v/.cmp/.inc/.bsf
│   └── atan.qip, atan.v, atan_bb.v
├── report/
│   ├── Отчет по 3 ЛР.docx
│   └── Отчет по 3 ЛР.pdf
└── screenshots/
    ├── compilation_report.png
    ├── fmax_0c.png
    ├── fmax_85c.png
    ├── modelsim_waveforms.png
    └── rtl_main_top.png
```

## Screenshots

| Preview | Description |
|---------|-------------|
| `screenshots/rtl_main_top.png` | Quartus RTL Viewer — `main_top` top-level schematic |
| `screenshots/modelsim_waveforms.png` | ModelSim waveform of the generated output signal (analog view) |
| `screenshots/compilation_report.png` | Quartus compilation report — resource utilization |
| `screenshots/fmax_0c.png` | Timing Analyzer Fmax Summary at 0 °C |
| `screenshots/fmax_85c.png` | Timing Analyzer Fmax Summary at 85 °C |

## Documentation

The complete university lab report (in Russian) is included as both DOCX and PDF:

- [`report/Отчет по 3 ЛР.docx`](report/Отчет%20по%203%20ЛР.docx)
- [`report/Отчет по 3 ЛР.pdf`](report/Отчет%20по%203%20ЛР.pdf)

It contains the variant assignment and parameters, source code of all modules, testbench, ModelSim waveforms, RTL schematic, resource utilization, maximum clock frequencies, board test results table and conclusions.
