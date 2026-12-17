#!/bin/bash
# Run the self-checking SoC simulation with Vivado xsim.
set -e
HERE="$(cd "$(dirname "$0")" && pwd)"
FPGA="$(cd "$HERE/.." && pwd)"
OUT="${OUT:-$FPGA/sim/work}"

export PATH=/tools/Xilinx/Vivado/2022.2/bin:$PATH

rm -rf "$OUT"
mkdir -p "$OUT"
cd "$OUT"

cp -f "$FPGA/rtl/soc/rom_init.hex" .
cp -f "$(dirname $(which xvlog))/../../data/verilog/src/glbl.v" . 2>/dev/null || \
    cp -f /tools/Xilinx/Vivado/2022.2/data/verilog/src/glbl.v .

xvlog --nolog -sv \
    glbl.v \
    "$FPGA/rtl/soc/"*.sv "$FPGA/rtl/riscv/"*.sv "$FPGA/sim/soc_tb.sv"

xvlog --nolog \
    "$FPGA/rtl/periph/lib/"*.v \
    "$FPGA/rtl/periph/cmsdk/cmsdk_ahb_to_apb.v" \
    "$FPGA/rtl/periph/uart/"*.v \
    "$FPGA/rtl/periph/uart/uart_pe_core/"*.v

xelab --nolog -sv -debug typical -timescale 1ns/1ps -L unisims_ver soc_tb glbl -s soc_tb_sim
xsim  --nolog soc_tb_sim -runall
