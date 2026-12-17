#=============================================================================
# top.xdc - KU060 board constraints for the Hello World SoC
#
# Board:  XCKU060-FFVA1156-2-I
# Pins inherited from the reference project
#   fpga_ku6_soc_ca_full_vivado/fpga_ku6_mcu_full_pin_assignments.xdc
#
# Ports of soc_top: CLK (200 MHz), RSTN, TXD, RXD
#=============================================================================

#-----------------------------------------------------------------------------
# Pin assignments
#-----------------------------------------------------------------------------
set_property -dict {PACKAGE_PIN D24  IOSTANDARD LVCMOS18} [get_ports CLK]
set_property -dict {PACKAGE_PIN AN9  IOSTANDARD LVCMOS33} [get_ports RSTN]
set_property -dict {PACKAGE_PIN AD10 IOSTANDARD LVCMOS33} [get_ports TXD]
set_property -dict {PACKAGE_PIN AE10 IOSTANDARD LVCMOS33} [get_ports RXD]

#-----------------------------------------------------------------------------
# Clock: 200 MHz oscillator on CLK
#-----------------------------------------------------------------------------
create_clock -period 5.000 -name clk_200m -waveform {0.000 2.500} [get_ports CLK]

# clk_50m comes from a BUFGCE_DIV (/4) driven by CLK.  Declare it as a
# generated clock so its 20 ns period is analysed independently of the
# 200 MHz input.
create_generated_clock -name clk_50m -source [get_ports CLK] \
    -divide_by 4 [get_pins u_bufg_clk/O]

# Both clocks come from the same source, therefore they are synchronous and
# need no clock-group exception.

#-----------------------------------------------------------------------------
# Reset: asynchronous push button, synchronously released in the clk domain.
# rst_sync is a 2-flop synchronizer, so mark it ASYNC_REG.
#-----------------------------------------------------------------------------
set_false_path -from [get_ports RSTN]
set_property ASYNC_REG TRUE [get_cells -hier -filter {NAME =~ *rst_sync_reg*}]

#-----------------------------------------------------------------------------
# UART: TXD is a registered output, RXD is asynchronous
#-----------------------------------------------------------------------------
set_false_path -from [get_ports RXD]

#-----------------------------------------------------------------------------
# I/O register / unused-pin DRC waivers (same policy as the reference project)
#-----------------------------------------------------------------------------
set_property SEVERITY {Warning} [get_drc_checks NSTD-1]
set_property SEVERITY {Warning} [get_drc_checks UCIO-1]

#-----------------------------------------------------------------------------
# Bitstream / configuration
#-----------------------------------------------------------------------------
set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]
set_property BITSTREAM.GENERAL.COMPRESS       true  [current_design]
set_property BITSTREAM.CONFIG.CONFIGRATE      50    [current_design]
set_property BITSTREAM.CONFIG.SPI_BUSWIDTH    4     [current_design]
set_property BITSTREAM.CONFIG.SPI_FALL_EDGE   Yes   [current_design]
