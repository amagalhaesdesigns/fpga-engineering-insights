# ==============================================================================
# FPGA Engineering Insights
# Episode 01 - Avalon-MM Reset Management
#
# File: run_simulation.do
# Description:
#   Compiles and simulates the Avalon-MM write master, comparing
#   unsafe and graceful reset strategies under backpressure.
#
# Compatibility:
#   ModelSim Intel FPGA Edition 10.5b
#   VHDL-2008
# ==============================================================================

# Stop this macro on error without closing ModelSim.
onerror {abort}

# ------------------------------------------------------------------------------
# 1. Resolve project directories
# ------------------------------------------------------------------------------

# ModelSim 10.5b may report only the DO file's name via [info script].
# Support invocation from either the episode directory or its simulation dir.

set CURRENT_DIR [file normalize [pwd]]

if {[string equal -nocase [file tail $CURRENT_DIR] "simulation"]} {
    set SCRIPT_DIR $CURRENT_DIR
    set PROJECT_DIR [file dirname $SCRIPT_DIR]
} else {
    set PROJECT_DIR $CURRENT_DIR
    set SCRIPT_DIR [file join $PROJECT_DIR simulation]
}

# ------------------------------------------------------------------------------
# 2. Define and validate source files
# ------------------------------------------------------------------------------

set RTL_FILE [file join $PROJECT_DIR rtl avalon_mm_write_master.vhd]
set TB_FILE [file join $SCRIPT_DIR tb_avalon_mm_write_master.vhd]
set WORK_DIR [file join $SCRIPT_DIR work]

foreach SOURCE_FILE [list $RTL_FILE $TB_FILE] {
    if {![file isfile $SOURCE_FILE]} {
        error "Source file not found: $SOURCE_FILE"
    }
}

puts "============================================================"
puts "FPGA Engineering Insights - Episode 01"
puts "Avalon-MM Reset Management"
puts "============================================================"
puts "Project directory    : $PROJECT_DIR"
puts "Simulation directory : $SCRIPT_DIR"
puts "RTL source           : $RTL_FILE"
puts "Testbench source     : $TB_FILE"
puts "Work library         : $WORK_DIR"
puts "============================================================"

# ------------------------------------------------------------------------------
# 3. Create and map the simulation library
# ------------------------------------------------------------------------------

if {![file isdirectory $WORK_DIR]} {
    vlib $WORK_DIR
}

vmap work $WORK_DIR

# ------------------------------------------------------------------------------
# 4. Compile RTL and testbench
# ------------------------------------------------------------------------------

puts "Compiling RTL..."

vcom -2008 $RTL_FILE

puts "Compiling testbench..."

vcom -2008 $TB_FILE

# ------------------------------------------------------------------------------
# 5. Load simulation
# ------------------------------------------------------------------------------

puts "Loading simulation..."

vsim work.tb_avalon_mm_write_master

# Clear previously displayed waveform signals.
delete wave *

# ------------------------------------------------------------------------------
# 6. Control signals
# ------------------------------------------------------------------------------

add wave -divider "Control Signals"

add wave sim:/tb_avalon_mm_write_master/clk
add wave sim:/tb_avalon_mm_write_master/reset_n
add wave sim:/tb_avalon_mm_write_master/start
add wave sim:/tb_avalon_mm_write_master/op_reset
add wave sim:/tb_avalon_mm_write_master/stall

# ------------------------------------------------------------------------------
# 7. Unsafe reset instance
# ------------------------------------------------------------------------------

add wave -divider "Unsafe Reset"

add wave sim:/tb_avalon_mm_write_master/unsafe_busy
add wave sim:/tb_avalon_mm_write_master/unsafe_write

add wave -radix hexadecimal \
    sim:/tb_avalon_mm_write_master/unsafe_data

add wave -radix unsigned \
    sim:/tb_avalon_mm_write_master/unsafe_accepted

add wave sim:/tb_avalon_mm_write_master/unsafe_applied

# ------------------------------------------------------------------------------
# 8. Graceful reset instance
# ------------------------------------------------------------------------------

add wave -divider "Graceful Reset"

add wave sim:/tb_avalon_mm_write_master/safe_busy
add wave sim:/tb_avalon_mm_write_master/safe_write

add wave -radix hexadecimal \
    sim:/tb_avalon_mm_write_master/safe_data

add wave -radix unsigned \
    sim:/tb_avalon_mm_write_master/safe_accepted

add wave sim:/tb_avalon_mm_write_master/safe_applied

# ------------------------------------------------------------------------------
# 9. Configure waveform visualization
# ------------------------------------------------------------------------------

configure wave -namecolwidth 250
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -timelineunits ns

# ------------------------------------------------------------------------------
# 10. Execute simulation
# ------------------------------------------------------------------------------

puts "============================================================"
puts "Starting simulation..."
puts "============================================================"

run -all

# ------------------------------------------------------------------------------
# 11. Adjust waveform visualization
# ------------------------------------------------------------------------------

wave zoom full