# Portable ModelSim script for Lab 2 (full board project)
# Run from the repository root:
#     do simulation/modelsim/lab2_run_msim_rtl_verilog.do

transcript on

if {![file isfile lab2.v] || ![file isfile board_top.v] || ![file isfile test.v]} {
    error "Change to the repository root before running this script."
}

if {![file isdirectory work]} {
    vlib work
}
vmap work work

vlog -vlog01compat -work work lab2.v bin2bcd.v bcd2sev.v board_top.v test.v
vsim -t 1ps -voptargs=+acc work.test

add wave -r sim:/test/*
view structure
view signals
run -all
