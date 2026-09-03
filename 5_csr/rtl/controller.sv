module controller(input  logic       clk,
                 input  logic       reset,
                 input  logic [6:0] op,
                 input  logic [2:0] funct3,
                 input  logic       funct7b5,
                 input  logic [3:0] Flags,
                 input  logic       Misaligned,     // misaligned load exception
                 output logic [2:0] ImmSrc,
                 output logic [1:0] ALUSrcA, ALUSrcB,
                 output logic [1:0] ResultSrc,
                 output logic       AdrSrc,
                 output logic [3:0] ALUControl,
                 output logic       IRWrite, PCWrite,
                 output logic       RegWrite, MemWrite,
                 output logic       LoadType,     // lbu
                 output logic       StoreType,    // sb
                 output logic       PCTargetSrc,  // jalr
                 // Exception signals
                 output logic       CauseWrite,
                 output logic       EPCWrite,
                 // CSR signals
                 output logic       CSRWrite);    // CSR write enable

  logic [1:0] ALUOp;
  logic       Branch, PCUpdate;
  logic       branchtaken;

  // Main FSM (with misaligned exception and CSR support)
  mainfsm fsm(clk, reset, op, funct3, Misaligned,
              ALUSrcA, ALUSrcB, ResultSrc, AdrSrc,
              IRWrite, PCUpdate, RegWrite, MemWrite,
              ALUOp, Branch,
              CauseWrite, EPCWrite,
              CSRWrite);

  // ALU Decoder
  aludec  ad(op[5], funct3, funct7b5, ALUOp, ALUControl);

  // Instruction Decoder
  instrdec id(op, ImmSrc);

  // Branch logic
  lsu     lsu(funct3, LoadType, StoreType);
  bu      branchunit(Branch, Flags, funct3, branchtaken);

  assign PCWrite = branchtaken | PCUpdate;

endmodule
