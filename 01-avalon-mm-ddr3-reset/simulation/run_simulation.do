# Run from the episode's simulation directory in ModelSim/Questa Transcript.
onerror {quit -code 1}
if {![file isdirectory work]} {vlib work}
vmap work work
vcom -2008 ../rtl/avalon_mm_write_master.vhd
vcom -2008 tb_avalon_mm_write_master.vhd
vsim work.tb_avalon_mm_write_master
add wave -radix hexadecimal sim:/tb_avalon_mm_write_master/*
run -all
