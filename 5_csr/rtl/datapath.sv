module datapath(input  logic        clk, reset,
                input  logic [2:0]  ImmSrc,
                input  logic [1:0]  ALUSrcA, ALUSrcB,
                input  logic [1:0]  ResultSrc,
                input  logic        AdrSrc,
                input  logic        IRWrite, PCWrite,
                input  logic        RegWrite, MemWrite,
                input  logic [3:0]  alucontrol,
                input  logic        LoadType, StoreType, // lbu, sb
                input  logic        PCTargetSrc,
                // Exception signals
                input  logic        CauseWrite,
                input  logic        EPCWrite,
                output logic        Misaligned,            // misaligned load detection
                // CSR signals
                input  logic        CSRWrite,              // CSR write enable
                output logic [6:0]  op,
                output logic [2:0]  funct3,
                output logic        funct7b5,
                output logic [3:0]  Flags,
                output logic [31:0] Adr,
                input  logic [31:0] ReadData,
                output logic [31:0] WriteData);

  logic [31:0] PC, OldPC, Instr, immext, ALUResult;
  logic [31:0] SrcA, SrcB, RD1, RD2, A;
  logic [31:0] Result, Data, ALUOut;
  // Exception handling registers
  logic [31:0] mtvec, mcause, mepc;
  logic [31:0] ResultWithExc;  // Result mux including mtvec
  // CSR signals
  logic [31:0] CSROld, CSRWriteData, WD3;
  logic [11:0] CSRAddr;

  // next PC logic
  flopenr #(32) pcreg(clk, reset, PCWrite, ResultWithExc, PC);
  flopenr #(32) oldpcreg(clk, reset, IRWrite, PC, OldPC);

  // memory logic
  mux2    #(32) adrmux(PC, ResultWithExc, AdrSrc, Adr);
  flopenr #(32) ir(clk, reset, IRWrite, ReadData, Instr);
  flopr   #(32) datareg(clk, reset, ReadData, Data);

  // CSR address and data
  assign CSRAddr = Instr[31:20];      // CSR address from immediate field
  assign CSRWriteData = RD1;          // rs1 value to OR with CSR

  // CSR Register File
  csr_regfile csrf(clk, CSRWrite, CSRAddr, CSRWriteData, CSROld);

  // register file logic
  // WD3 mux: select Result (normal) or CSROld (for csrrs writing rd)
  mux2    #(32) wd3mux(ResultWithExc, CSROld, CSRWrite, WD3);
  regfile       rf(clk, RegWrite, Instr[19:15], Instr[24:20],
                   Instr[11:7], WD3, RD1, RD2);
  extend        ext(Instr[31:7], ImmSrc, immext);
  flopr  #(32)  srcareg(clk, reset, RD1, A);
  flopr  #(32)  wdreg(clk, reset, RD2, WriteData);

  // ALU logic
  mux3   #(32)  srcamux(PC, OldPC, A, ALUSrcA, SrcA);
  mux3   #(32)  srcbmux(WriteData, immext, 32'd4, ALUSrcB, SrcB);
  alu           alu(SrcA, SrcB, alucontrol, ALUResult, Flags);
  flopr  #(32)  aluoutreg(clk, reset, ALUResult, ALUOut);

  // Expanded result mux: ALUOut, Data, ALUResult, mtvec
  mux4   #(32)  resmux(ALUOut, Data, ALUResult, mtvec, ResultSrc, ResultWithExc);

  // Exception: Misaligned load detection
  assign Misaligned = (ALUResult[1:0] != 2'b00);

  // mtvec: exception handler entry address
  flopr   #(32) mtvecreg(clk, reset, 32'h00000100, mtvec);

  // mcause: cause code register (4 = misaligned load)
  flopenr #(32) mcausereg(clk, reset, CauseWrite, 32'd4, mcause);

  // mepc: exception PC register
  flopenr #(32) mepcreg(clk, reset, EPCWrite, OldPC, mepc);

  // outputs to control unit
  assign op       = Instr[6:0];
  assign funct3   = Instr[14:12];
  assign funct7b5 = Instr[30];

endmodule
