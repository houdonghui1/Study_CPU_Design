#=============================================================================
# build.tcl - Vivado non-project build for the Hello World SoC
#
#   vivado -mode batch -source scripts/build.tcl            (full flow)
#   vivado -mode batch -source scripts/build.tcl -tclargs synth
#
#   Steps: synth -> opt -> place -> phys_opt -> route -> bitstream
#   Output: build/soc_top.bit, build/soc_top.bin and the report files
#=============================================================================

set PART      xcku060-ffva1156-2-i
set TOP       soc_top
set PROJ      soc_top
set ROOT      [file normalize [file join [file dirname [info script]] ..]]
set BUILD_DIR [file join $ROOT build]

set STAGE "all"
if {[llength $argv] > 0} { set STAGE [lindex $argv 0] }

#-----------------------------------------------------------------------------
# Clean start
#-----------------------------------------------------------------------------
if {[file exists $BUILD_DIR]} { file delete -force $BUILD_DIR }
file mkdir $BUILD_DIR

create_project $PROJ $BUILD_DIR/$PROJ -part $PART -force
set_property target_language Verilog [current_project]

#-----------------------------------------------------------------------------
# Sources: SystemVerilog and Verilog-2001 must be read with different flags
#-----------------------------------------------------------------------------
set sv_files [concat \
    [glob -nocomplain [file join $ROOT rtl riscv *.sv]] \
    [glob -nocomplain [file join $ROOT rtl soc   *.sv]]]

set v_files [concat \
    [glob -nocomplain [file join $ROOT rtl periph lib *.v]] \
    [glob -nocomplain [file join $ROOT rtl periph cmsdk *.v]] \
    [glob -nocomplain [file join $ROOT rtl periph uart *.v]] \
    [glob -nocomplain [file join $ROOT rtl periph uart uart_pe_core *.v]]]

add_files -fileset sources_1 -norecurse $sv_files
add_files -fileset sources_1 -norecurse $v_files

set_property file_type SystemVerilog [get_files -of_objects [get_filesets sources_1] *.sv]

# The ROM image is a data file: keep it out of the compile list but make sure
# it is found by $readmemh (absolute path is passed as a generic below).
set rom_hex [file join $ROOT rtl soc rom_init.hex]
if {![file exists $rom_hex]} {
    error "ROM image not found: $rom_hex  (run 'make' in sw/ first)"
}

add_files -fileset constrs_1 -norecurse [file join $ROOT constraints top.xdc]

set_property top $TOP [current_fileset]
update_compile_order -fileset sources_1

#-----------------------------------------------------------------------------
# Synthesis
#-----------------------------------------------------------------------------
puts "=== synth_design ==="
synth_design -top $TOP -part $PART -flatten_hierarchy rebuilt \
             -generic ROM_INIT=$rom_hex

report_utilization      -file [file join $BUILD_DIR post_synth_util.rpt]
report_timing_summary   -file [file join $BUILD_DIR post_synth_timing.rpt]
write_checkpoint -force [file join $BUILD_DIR post_synth.dcp]

if {$STAGE eq "synth"} {
    puts "=== stopped after synthesis ==="
    exit
}

#-----------------------------------------------------------------------------
# Implementation
#-----------------------------------------------------------------------------
puts "=== opt_design ==="
opt_design -directive Explore

puts "=== place_design ==="
place_design -directive Explore

puts "=== phys_opt_design ==="
phys_opt_design -directive AggressiveExplore
phys_opt_design -aggressive_hold_fix

puts "=== route_design ==="
route_design -directive Explore

report_utilization    -file [file join $BUILD_DIR post_impl_util.rpt]
report_timing_summary -file [file join $BUILD_DIR post_impl_timing.rpt] \
                      -max_paths 10 -report_unconstrained
report_drc            -file [file join $BUILD_DIR post_impl_drc.rpt]

write_checkpoint -force [file join $BUILD_DIR post_route.dcp]

#-----------------------------------------------------------------------------
# Bitstream
#-----------------------------------------------------------------------------
puts "=== write_bitstream ==="
write_bitstream -force -bin_file [file join $BUILD_DIR $TOP.bit]

puts "=== done: [file join $BUILD_DIR $TOP.bit] ==="
