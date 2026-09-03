module riscvmulti(input  logic        clk, reset,
                  output logic        MemWrite,
                  output logic [31:0] Adr, WriteData,
                  input  logic [31:0] ReadData);

  logic        RegWrite, jump;
  logic [1:0]  ResultSrc;
  logic [2:0]  ImmSrc;      // expand to 3-bits for lui and auipc
  logic [3:0]  ALUControl;
  logic       PCWrite;
  logic       IRWrite;
  logic [1:0]  ALUSrcA;
  logic [1:0]  ALUSrcB;
  logic       AdrSrc;
  logic [3:0]  Flags;  // added for other branches
  logic [6:0]  op;
  logic [2:0]  funct3;
  logic        funct7b5;
  logic        LoadType;    // added for lbu
  logic        StoreType;   // added for sb
  logic        PCTargetSrc; // added for jalr
  // Exception signals
  logic        Misaligned;
  logic        CauseWrite;
  logic        EPCWrite;
  // CSR signals
  logic        CSRWrite;

  controller c(clk, reset, op, funct3, funct7b5, Flags, Misaligned,
               ImmSrc, ALUSrcA, ALUSrcB,
               ResultSrc, AdrSrc, ALUControl,
               IRWrite, PCWrite, RegWrite, MemWrite,
               LoadType, StoreType,                   // lbu, sb
               PCTargetSrc,                           // jalr
               CauseWrite, EPCWrite,                  // exception
               CSRWrite);                             // CSR

  datapath   dp(clk, reset,
                ImmSrc, ALUSrcA, ALUSrcB,
                ResultSrc, AdrSrc, IRWrite, PCWrite,
                RegWrite, MemWrite, ALUControl,
                LoadType, StoreType, PCTargetSrc,
                CauseWrite, EPCWrite, Misaligned,     // exception
                CSRWrite,                             // CSR
                op, funct3,
                funct7b5, Flags, Adr, ReadData, WriteData);
endmodule
