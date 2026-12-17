simSetSimulator "-vcssv" -exec \
           "/home/houdonghui/OPEN_SOURCE/Study_CPU_Design/1_single_cycle/sim/simv" \
           -args
debImport "-dbdir" \
          "/home/houdonghui/OPEN_SOURCE/Study_CPU_Design/1_single_cycle/sim/simv.daidir"
debLoadSimResult \
           /home/houdonghui/OPEN_SOURCE/Study_CPU_Design/1_single_cycle/sim/waveform.fsdb
wvCreateWindow
verdiWindowRestoreUserLayout -win $_Verdi_1 "UserMode_1"
wvSelectGroup -win $_nWave2 {G1}
wvRestoreSignal -win $_nWave2 \
           "/home/houdonghui/OPEN_SOURCE/Study_CPU_Design/1_single_cycle/sim/signal.rc" \
           -overWriteAutoAlias on -appendSignals on
wvScrollDown -win $_nWave2 8
wvScrollDown -win $_nWave2 3
verdiWindowRestoreUserLayout -win $_Verdi_1 "UserMode_1"
nMemCreateWindow
nMemGetVariable -win $_nMem0 -var testbench.dut.rvsingle.dp.rf.rf -delim . -from \
           DUMPED_BY_SIMULATOR -addrRange {[31:0]} -wordBitRange {[31:0]} \
           -wordsInOneRow 1
nMemSetDispOptions -win $_nMem0 -sync TRUE
wvZoomOut -win $_nWave2
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollDown -win $_nWave2 0
wvZoomIn -win $_nWave2
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvSetCursor -win $_nWave2 9.416810 -snap {("G1" 1)}
wvSetCursor -win $_nWave2 15.956261 -snap {("G1" 2)}
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvSetCursor -win $_nWave2 14.386792 -snap {("G1" 1)}
wvSetCursor -win $_nWave2 29.296741 -snap {("G1" 1)}
wvSetCursor -win $_nWave2 40.544597 -snap {("G1" 1)}
wvSetCursor -win $_nWave2 29.296741 -snap {("G1" 1)}
wvSetCursor -win $_nWave2 19.618353 -snap {("G1" 1)}
wvSetCursor -win $_nWave2 4.577616 -snap {("G1" 1)}
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvSetCursor -win $_nWave2 9.416810 -snap {("G1" 1)}
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
srcDeselectAll -win $_nTrace1
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 9
wvScrollUp -win $_nWave2 9
wvSelectGroup -win $_nWave2 {dp}
wvSaveSignal -win $_nWave2 \
           "/home/houdonghui/OPEN_SOURCE/Study_CPU_Design/1_single_cycle/sim/signal.rc"
verdiWindowResize -win $_Verdi_1 "933" "178" "1440" "752"
verdiWindowResize -win $_Verdi_1 "959" "26" "960" "1016"
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvSetCursor -win $_nWave2 29.765402 -snap {("G1" 1)}
wvSetCursor -win $_nWave2 21.222865 -snap {("G1" 2)}
wvSetCursor -win $_nWave2 36.038828 -snap {("dmem" 1)}
wvSetCursor -win $_nWave2 21.489819 -snap {("G1" 2)}
wvSetCursor -win $_nWave2 16.150734 -snap {("G1" 3)}
wvSetCursor -win $_nWave2 15.082917 -snap {("G1" 2)}
wvSetCursor -win $_nWave2 14.415531 -snap {("G1" 1)}
wvSetCursor -win $_nWave2 40.577050 -snap {("G1" 1)}
wvSetCursor -win $_nWave2 44.447887 -snap {("G1" 1)}
wvSetCursor -win $_nWave2 30.299311 -snap {("G1" 1)}
wvSetCursor -win $_nWave2 20.555479 -snap {("G1" 1)}
wvSetCursor -win $_nWave2 10.277740 -snap {("G1" 1)}
nMemSetDispOptions -win $_nMem0 -addrRadix Dec
nMemSetDispOptions -win $_nMem0 -addrRadix Oct
nMemSetDispOptions -win $_nMem0 -addrRadix Hex
nMemSetDispOptions -win $_nMem0 -addrRadix Dec
nMemGetVariable -win $_nMem0 -var testbench.dut.rvsingle.dp.rf.rf -delim . -from \
           DUMPED_BY_SIMULATOR -addrRange {[31:0]} -wordBitRange {[31:0]} \
           -wordsInOneRow 1
wvSetCursor -win $_nWave2 30.432788 -snap {("G1" 1)}
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvSelectSignal -win $_nWave2 {( "dp" 2 )} 
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 7
wvSelectSignal -win $_nWave2 {( "rf" 2 )} 
wvSelectSignal -win $_nWave2 {( "rf" 3 )} 
wvSelectSignal -win $_nWave2 {( "rf" 4 )} 
wvSelectSignal -win $_nWave2 {( "rf" 6 )} 
wvSelectSignal -win $_nWave2 {( "dp" 5 )} 
wvScrollUp -win $_nWave2 3
wvScrollUp -win $_nWave2 3
wvSelectSignal -win $_nWave2 {( "cu" 11 )} 
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 2
wvScrollDown -win $_nWave2 3
wvSelectSignal -win $_nWave2 {( "cu" 8 )} 
wvSelectSignal -win $_nWave2 {( "cu" 12 )} 
wvSelectSignal -win $_nWave2 {( "cu" 5 )} 
wvScrollDown -win $_nWave2 6
wvSelectSignal -win $_nWave2 {( "dp" 7 )} 
wvScrollUp -win $_nWave2 3
wvScrollDown -win $_nWave2 3
wvSelectSignal -win $_nWave2 {( "dp" 5 )} 
wvSelectSignal -win $_nWave2 {( "dp" 6 )} 
wvSelectSignal -win $_nWave2 {( "rf" 5 )} 
wvSelectSignal -win $_nWave2 {( "cu" 9 )} 
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollDown -win $_nWave2 0
wvSetCursor -win $_nWave2 39.642710 -snap {("G1" 1)}
wvSetCursor -win $_nWave2 29.405014 -snap {("G1" 1)}
wvSetCursor -win $_nWave2 39.415799 -snap {("G1" 1)}
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvSelectSignal -win $_nWave2 {( "rf" 6 )} 
wvSelectSignal -win $_nWave2 {( "dp" 4 )} 
wvSelectSignal -win $_nWave2 {( "cu" 8 )} 
wvSelectSignal -win $_nWave2 {( "dp" 5 )} 
wvScrollUp -win $_nWave2 4
wvScrollUp -win $_nWave2 4
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 6
wvScrollDown -win $_nWave2 3
wvSelectSignal -win $_nWave2 {( "cu" 12 )} 
wvSelectSignal -win $_nWave2 {( "dp" 7 )} 
wvSelectSignal -win $_nWave2 {( "cu" 5 )} 
wvSelectSignal -win $_nWave2 {( "dp" 7 )} 
wvScrollUp -win $_nWave2 2
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvSelectSignal -win $_nWave2 {( "dmem" 2 )} 
srcHBSelect "testbench.dut.rvsingle.dp" -win $_nTrace1
srcSetScope -win $_nTrace1 "testbench.dut.rvsingle.dp" -delim "."
srcHBSelect "testbench.dut.rvsingle.dp" -win $_nTrace1
srcDeselectAll -win $_nTrace1
srcSelect -signal "ALUResult" -line 31 -pos 1 -win $_nTrace1
srcDeselectAll -win $_nTrace1
srcSelect -signal "ALUResult" -line 31 -pos 1 -win $_nTrace1
srcAction -pos 30 14 3 -win $_nTrace1 -name "ALUResult" -ctrlKey off
srcBackwardHistory -win $_nTrace1
srcHBSelect "testbench.dut.rvsingle.dp" -win $_nTrace1
srcDeselectAll -win $_nTrace1
srcSelect -win $_nTrace1 -range {31 31 15 16 1 1}
srcDeselectAll -win $_nTrace1
srcDeselectAll -win $_nTrace1
srcSelect -win $_nTrace1 -range {31 31 15 16 1 1}
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollUp -win $_nWave2 1
srcDeselectAll -win $_nTrace1
srcSelect -signal "ALUResult" -line 10 -pos 1 -win $_nTrace1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 2
wvScrollDown -win $_nWave2 5
wvScrollDown -win $_nWave2 2
wvScrollDown -win $_nWave2 6
srcDeselectAll -win $_nTrace1
srcDeselectAll -win $_nTrace1
srcSelect -signal "ALUResult" -line 10 -pos 1 -win $_nTrace1
wvSetPosition -win $_nWave2 {("cu" 7)}
wvSetPosition -win $_nWave2 {("cu" 6)}
wvSetPosition -win $_nWave2 {("cu" 7)}
wvSetPosition -win $_nWave2 {("cu" 9)}
wvSetPosition -win $_nWave2 {("cu" 10)}
wvSetPosition -win $_nWave2 {("G1" 0)}
wvSetPosition -win $_nWave2 {("dp" 6)}
wvSetPosition -win $_nWave2 {("dp" 7)}
wvSetPosition -win $_nWave2 {("dp" 6)}
wvAddSignal -win $_nWave2 "/testbench/dut/rvsingle/dp/ALUResult\[31:0\]"
wvSetPosition -win $_nWave2 {("dp" 6)}
wvSetPosition -win $_nWave2 {("dp" 7)}
wvScrollDown -win $_nWave2 9
wvSaveSignal -win $_nWave2 \
           "/home/houdonghui/OPEN_SOURCE/Study_CPU_Design/1_single_cycle/sim/signal.rc"
wvSelectSignal -win $_nWave2 {( "dp" 8 )} 
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollDown -win $_nWave2 0
wvSetCursor -win $_nWave2 29.671968 -snap {("G1" 1)}
wvSetCursor -win $_nWave2 40.350139 -snap {("G1" 1)}
wvSetCursor -win $_nWave2 29.805445 -snap {("G1" 1)}
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvSetCursor -win $_nWave2 39.015368 -snap {("G1" 1)}
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvSelectSignal -win $_nWave2 {( "rf" 4 )} 
wvSetCursor -win $_nWave2 30.205877 -snap {("rf" 3)}
wvSetCursor -win $_nWave2 39.816231 -snap {("rf" 3)}
wvScrollUp -win $_nWave2 4
wvScrollUp -win $_nWave2 3
wvSelectSignal -win $_nWave2 {( "cu" 1 )} 
wvSelectSignal -win $_nWave2 {( "cu" 1 )} 
srcHBSelect "testbench.dut.rvsingle.dp.alu" -win $_nTrace1
srcHBSelect "testbench.dut.rvsingle.c" -win $_nTrace1
srcSetScope -win $_nTrace1 "testbench.dut.rvsingle.c" -delim "."
srcHBSelect "testbench.dut.rvsingle.c" -win $_nTrace1
srcHBSelect "testbench.dut.rvsingle.c.ad" -win $_nTrace1
srcSetScope -win $_nTrace1 "testbench.dut.rvsingle.c.ad" -delim "."
srcHBSelect "testbench.dut.rvsingle.c.ad" -win $_nTrace1
srcHBSelect "testbench.dut.rvsingle.c.md" -win $_nTrace1
srcSetScope -win $_nTrace1 "testbench.dut.rvsingle.c.md" -delim "."
srcHBSelect "testbench.dut.rvsingle.c.md" -win $_nTrace1
srcDeselectAll -win $_nTrace1
srcSelect -signal "Branch" -line 4 -pos 1 -win $_nTrace1
srcHBSelect "testbench.dut.rvsingle.c" -win $_nTrace1
srcSetScope -win $_nTrace1 "testbench.dut.rvsingle.c" -delim "."
srcHBSelect "testbench.dut.rvsingle.c" -win $_nTrace1
srcHBSelect "testbench.dut.rvsingle.c.ad" -win $_nTrace1
srcSetScope -win $_nTrace1 "testbench.dut.rvsingle.c.ad" -delim "."
srcHBSelect "testbench.dut.rvsingle.c.ad" -win $_nTrace1
srcHBSelect "testbench.dut.rvsingle.c.md" -win $_nTrace1
srcHBSelect "testbench.dut.rvsingle.c.md" -win $_nTrace1
srcHBSelect "testbench.dut.rvsingle.c.md" -win $_nTrace1
srcHBSelect "testbench.dut.rvsingle.c.md" -win $_nTrace1
srcSetScope -win $_nTrace1 "testbench.dut.rvsingle.c.md" -delim "."
srcHBSelect "testbench.dut.rvsingle.c.md" -win $_nTrace1
srcDeselectAll -win $_nTrace1
srcSelect -signal "ALUOp" -line 7 -pos 1 -win $_nTrace1
wvSetPosition -win $_nWave2 {("G1" 0)}
wvSetPosition -win $_nWave2 {("G1" 1)}
wvSetPosition -win $_nWave2 {("G1" 2)}
wvSetPosition -win $_nWave2 {("G1" 3)}
wvSetPosition -win $_nWave2 {("G1" 4)}
wvSetPosition -win $_nWave2 {("dmem" 0)}
wvSetPosition -win $_nWave2 {("dmem" 1)}
wvSetPosition -win $_nWave2 {("dmem" 2)}
wvSetPosition -win $_nWave2 {("dmem" 3)}
wvSetPosition -win $_nWave2 {("dmem" 4)}
wvSetPosition -win $_nWave2 {("cu" 0)}
wvSetPosition -win $_nWave2 {("cu" 1)}
wvSetPosition -win $_nWave2 {("cu" 2)}
wvSetPosition -win $_nWave2 {("cu" 3)}
wvSetPosition -win $_nWave2 {("G1" 0)}
wvSetPosition -win $_nWave2 {("cu" 5)}
wvSetPosition -win $_nWave2 {("cu" 4)}
wvSetPosition -win $_nWave2 {("cu" 5)}
wvSetPosition -win $_nWave2 {("cu" 4)}
wvSetPosition -win $_nWave2 {("cu" 5)}
wvSetPosition -win $_nWave2 {("cu" 6)}
wvSetPosition -win $_nWave2 {("cu" 5)}
wvSetPosition -win $_nWave2 {("cu" 4)}
wvSetPosition -win $_nWave2 {("cu" 5)}
wvSetPosition -win $_nWave2 {("cu" 6)}
wvSetPosition -win $_nWave2 {("cu" 7)}
wvSetPosition -win $_nWave2 {("cu" 8)}
wvSetPosition -win $_nWave2 {("cu" 9)}
wvSetPosition -win $_nWave2 {("cu" 10)}
wvSetPosition -win $_nWave2 {("cu" 11)}
wvAddSignal -win $_nWave2 "/testbench/dut/rvsingle/c/md/ALUOp\[1:0\]"
wvSetPosition -win $_nWave2 {("cu" 11)}
wvSetPosition -win $_nWave2 {("cu" 12)}
wvScrollDown -win $_nWave2 2
wvSaveSignal -win $_nWave2 \
           "/home/houdonghui/OPEN_SOURCE/Study_CPU_Design/1_single_cycle/sim/signal.rc"
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvSetCursor -win $_nWave2 49.560062 -snap {("G1" 1)}
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvSetCursor -win $_nWave2 39.949708 -snap {("dp" 1)}
wvScrollUp -win $_nWave2 2
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvSetCursor -win $_nWave2 49.693539 -snap {("cu" 1)}
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 3
wvSelectSignal -win $_nWave2 {( "rf" 2 )} 
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollUp -win $_nWave2 1
wvSetCursor -win $_nWave2 59.630912 -snap {("rf" 4)}
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollUp -win $_nWave2 1
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvSaveSignal -win $_nWave2 \
           "/home/houdonghui/OPEN_SOURCE/Study_CPU_Design/1_single_cycle/sim/signal.rc"
debExit
