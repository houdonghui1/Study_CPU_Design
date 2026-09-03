module testbench();

  logic        clk;
  logic        reset;

  logic [31:0] WriteData, DataAdr;
  logic        MemWrite;

  // instantiate device to be tested
  top dut(clk, reset, WriteData, DataAdr, MemWrite);

  // initialize test
  initial
    begin
      reset <= 1; # 22; reset <= 0;
    end

  // generate clock to sequence tests
  always
    begin
      clk <= 1; # 5; clk <= 0; # 5;
    end

  // check results
  always @(negedge clk)
    begin
      if(MemWrite) begin
        if(DataAdr === 216 & WriteData === 4140) begin
          $display("Simulation succeeded");
          $stop;
        end
      end
    end

  // watchdog: 防超时机制 (时钟周期 10ns, 100us = 10000 周期, 足够程序跑完)
  initial begin
    #100000;
    $display("Simulation failed: timeout!");
    $finish;
  end

  // dump FSDB 波形 (VCS 编译时 +define+DUMP_FSDB 生效, 供 Verdi 使用)
`ifdef DUMP_FSDB
  initial begin
    $fsdbDumpfile("waveform.fsdb");
    $fsdbDumpvars(0, testbench, "+all");
  end
`endif
endmodule
