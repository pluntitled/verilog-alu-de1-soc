# Portable ModelSim script for Lab 2 (parameterized ALU)
# Run from the repository root:
#     do lab2_run_msim_rtl_verilog.do
transcript on

if {![file isfile lab2.v] || ![file isfile test.v]} {
    error "Change to the repository root before running this script."
}

if {![file isdirectory work]} {
    vlib work
}
vmap work work
vlog -vlog01compat -work work lab2.v test.v
vsim -t 1ps -voptargs=+acc work.test

add wave -r sim:/test/*
run -all
