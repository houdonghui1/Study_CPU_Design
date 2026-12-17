#!/bin/bash
#=============================================================================
# sim_vcs.sh -- compile and run the self-checking SoC simulation with
#               Synopsys VCS, dump an FSDB waveform, then open it in Verdi.
#
# The RTL is simulated with plain Verilog/VCS only: no Xilinx UNISIM library
# is used.  The single Xilinx primitive in the design (BUFGCE_DIV) is replaced
# by the behavioural model in sim/xilinx_prim_stub.sv, which is compiled here
# and only here -- scripts/build.tcl globs from rtl/ so it never reaches
# synthesis.
#
# Usage:
#   scripts/sim_vcs.sh              # build, simulate, open Verdi
#   scripts/sim_vcs.sh --no-verdi   # build and simulate only (headless / CI)
#   scripts/sim_vcs.sh --reuse      # reuse the last build, re-simulate, open Verdi
#
# Environment overrides:
#   VCS_BIN, VCS_HOME, VERDI_HOME, OUT
#=============================================================================
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
FPGA="$(cd "$HERE/.." && pwd)"
OUT="${OUT:-$FPGA/sim/vcs_work}"

# ---------------------------------------------------------------------------
# Tool discovery
# ---------------------------------------------------------------------------
VCS_BIN="${VCS_BIN:-$(command -v vcs || true)}"
if [ -z "$VCS_BIN" ]; then
    VCS_BIN=/home/houdonghui/synopsys/vcs-mx/O-2018.09-SP2/bin/vcs
fi
if [ ! -x "$VCS_BIN" ]; then
    echo "ERROR: vcs not found; set VCS_BIN or put vcs on PATH" >&2
    exit 1
fi
VCS_HOME="${VCS_HOME:-$(cd "$(dirname "$VCS_BIN")/.." && pwd)}"

if [ -z "${VERDI_HOME:-}" ]; then
    for d in /home/houdonghui/synopsys/verdi/Verdi_O-2018.09-SP2 \
             /home/houdonghui/synopsys/verdi/*; do
        [ -x "$d/bin/verdi" ] && VERDI_HOME="$d" && break
    done
fi
VERDI_PLI="$VERDI_HOME/share/PLI/VCS/LINUX64"
if [ ! -f "$VERDI_PLI/novas.tab" ]; then
    echo "ERROR: Verdi PLI not found at $VERDI_PLI (set VERDI_HOME)" >&2
    exit 1
fi

# ---------------------------------------------------------------------------
# Argument parsing
# ---------------------------------------------------------------------------
RUN_VERDI=1
REBUILD=1
for arg in "$@"; do
    case "$arg" in
        --no-verdi) RUN_VERDI=0 ;;
        --reuse)    REBUILD=0 ;;
        -h|--help)  awk 'NR<3{next} /^#=====/{exit} {sub(/^# ?/,""); print}' "$0"; exit 0 ;;
        *) echo "ERROR: unknown argument '$arg' (try --help)" >&2; exit 1 ;;
    esac
done

# ---------------------------------------------------------------------------
# VCS environment
#
# The shell profile on this machine exports VCS_ARCH_OVERRIDE=linux, which
# makes $VCS_HOME/bin/get_vcs_arch.sh pick the 32-bit code path and then look
# for a non-existent $VCS_HOME/linux/bin/vcs1.  The vcs-mx 2018.09 install is
# 64-bit only, so the override has to go and VCS_TARGET_ARCH=linux64 has to be
# set instead.
# ---------------------------------------------------------------------------
unset VCS_ARCH_OVERRIDE
export VCS_TARGET_ARCH=linux64
export VCS_HOME
export VERDI_HOME
export LD_LIBRARY_PATH="$VCS_HOME/linux64/lib:$VERDI_PLI/lib/LINUX64:${LD_LIBRARY_PATH:-}"
export NOVAS_HOME="$VERDI_HOME"

# ---------------------------------------------------------------------------
# Work directory
# ---------------------------------------------------------------------------
if [ "$REBUILD" = 1 ]; then
    rm -rf "$OUT"
fi
mkdir -p "$OUT"
cd "$OUT"

# $readmemh() in soc_rom.sv uses a relative path, so the image has to sit in
# the directory simv runs from.
cp -f "$FPGA/rtl/soc/rom_init.hex" .

# ---------------------------------------------------------------------------
# Sources
#
# sim/xilinx_prim_stub.sv must come before the RTL.  The periph/ files are
# Verilog-2001 without `timescale, so the default comes from -timescale.
# ---------------------------------------------------------------------------
SV_SRCS=(
    "$FPGA/sim/xilinx_prim_stub.sv"
    "$FPGA/sim/soc_tb.sv"
    "$FPGA/rtl/soc/"*.sv
    "$FPGA/rtl/riscv/"*.sv
)
V_SRCS=(
    "$FPGA/rtl/periph/lib/"*.v
    "$FPGA/rtl/periph/cmsdk/"*.v
    "$FPGA/rtl/periph/uart/"*.v
    "$FPGA/rtl/periph/uart/uart_pe_core/"*.v
)

# ---------------------------------------------------------------------------
# Compile
#
# -LDFLAGS: Ubuntu 20.04 ships GNU ld 2.34, which rejects the unresolved
#   symbols that VCS 2018.09 expects the runtime loader to bind.  Relaxing
#   the check at link time is fine (--allow-shlib-undefined does not drop
#   symbols) but --no-as-needed is also required: without it ld discards
#   libsnpsmalloc/libvfs/... because nothing in the objects references them
#   directly, and simv then dies with
#     "libvcsucli.so: undefined symbol: snpsReallocFunc"
#   at run time.
# ---------------------------------------------------------------------------
if [ "$REBUILD" = 1 ]; then
    echo "==> compiling with $VCS_BIN"
    "$VCS_BIN" -full64 \
        -sverilog \
        -timescale=1ns/1ps \
        +define+FSDB \
        -debug_access+all \
        -kdb \
        -P "$VERDI_PLI/novas.tab" "$VERDI_PLI/pli.a" \
        -o simv \
        -LDFLAGS "-Wl,--no-as-needed -Wl,--allow-shlib-undefined" \
        "${SV_SRCS[@]}" "${V_SRCS[@]}" 2>&1 | tee compile.log
    # vcs does not propagate a useful exit status.
    if grep -qE '^Error-|undefined reference' compile.log; then
        echo "ERROR: VCS compile failed, see $OUT/compile.log" >&2
        exit 1
    fi
fi

if [ ! -x ./simv ]; then
    echo "ERROR: $OUT/simv missing; run without --reuse first" >&2
    exit 1
fi

# ---------------------------------------------------------------------------
# Simulate
# ---------------------------------------------------------------------------
echo "==> running simv"
set +e
./simv 2>&1 | tee sim.log
set -e

if ls ./*.fsdb >/dev/null 2>&1; then
    for f in ./*.fsdb; do
        echo "==> waveform: $OUT/${f#./} ($(stat -c %s "$f") bytes)"
    done
else
    echo "WARNING: no FSDB produced" >&2
fi

if ! grep -q 'RESULT: PASS' sim.log; then
    echo "ERROR: simulation did not report PASS, see $OUT/sim.log" >&2
    exit 1
fi
grep 'RESULT:' sim.log

# ---------------------------------------------------------------------------
# Verdi
# ---------------------------------------------------------------------------
if [ "$RUN_VERDI" = 1 ]; then
    FSDB="$(ls ./*.fsdb 2>/dev/null | head -1)"
    if [ -z "$FSDB" ]; then
        echo "ERROR: nothing to open in Verdi" >&2
        exit 1
    fi
    if [ -z "${DISPLAY:-}" ]; then
        echo "No DISPLAY set -- cannot start the Verdi GUI.  Open the waveform with:"
        echo "    DISPLAY=<your-display> verdi -ssf $OUT/${FSDB#./}"
        exit 0
    fi
    echo "==> opening ${FSDB#./} in Verdi"
    # Fully detach so the script (and any pipeline it runs in) returns
    # immediately and the GUI outlives this shell.
    setsid "$VERDI_HOME/bin/verdi" -nologo -ssf "${FSDB#./}" \
        -dbdir "$OUT/simv.daidir" > verdi.log 2>&1 < /dev/null &
    disown || true
    echo "    Verdi started (log: $OUT/verdi.log)"
else
    echo "Verdi skipped (--no-verdi).  Open the waveform with:"
    echo "    verdi -ssf $OUT/soc_tb.fsdb"
fi