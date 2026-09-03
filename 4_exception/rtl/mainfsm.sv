module mainfsm(input  logic         clk,
               input  logic         reset,
               input  logic [6:0]   op,
               input  logic         Misaligned,    // misaligned load exception
               output logic [1:0]   ALUSrcA, ALUSrcB,
               output logic [1:0]   ResultSrc,
               output logic         AdrSrc,
               output logic         IRWrite, PCUpdate,
               output logic         RegWrite, MemWrite,
               output logic [1:0]   ALUOp,
               output logic         Branch,
               // Exception handling signals
               output logic         CauseWrite,
               output logic         EPCWrite);

  typedef enum logic [3:0] {FETCH, DECODE, MEMADR, MEMREAD, MEMWB, MEMWRITE,
                            EXECUTER, EXECUTEI, ALUWB,
                            BEQ, JAL, UNKNOWN,
                            MISALIGNED} statetype;

  statetype state, nextstate;
  logic [14:0] controls;
  logic        PCUpdate_int;

  // state register
  always @(posedge clk or posedge reset)
    if (reset) state <= FETCH;
    else state <= nextstate;

  // next state logic (with misaligned exception check)
  always_comb
    case(state)
      FETCH:                     nextstate = DECODE;
      DECODE: casez(op)
                7'b0?00011:      nextstate = MEMADR;    // lw or sw
                7'b0110011:      nextstate = EXECUTER;  // R-type
                7'b0010011:      nextstate = EXECUTEI;  // addi
                7'b1100011:      nextstate = BEQ;       // beq
                7'b1101111:      nextstate = JAL;       // jal
                default:         nextstate = UNKNOWN;
              endcase
      MEMADR:
        if (op[5])               nextstate = MEMWRITE;   // sw
        else if (Misaligned)     nextstate = MISALIGNED; // misaligned lw
        else                     nextstate = MEMREAD;    // lw
      MEMREAD:                   nextstate = MEMWB;
      EXECUTER:                  nextstate = ALUWB;
      EXECUTEI:                  nextstate = ALUWB;
      JAL:                       nextstate = ALUWB;
      MISALIGNED:                nextstate = FETCH;
      default:                   nextstate = FETCH;
    endcase

  // state-dependent output logic
  always_comb
    case(state)
      FETCH:     controls = 15'b00_10_10_0_1100_00_0;
      DECODE:    controls = 15'b01_01_00_0_0000_00_0;
      MEMADR:    controls = 15'b10_01_00_0_0000_00_0;
      MEMREAD:   controls = 15'b00_00_00_1_0000_00_0;
      MEMWRITE:  controls = 15'b00_00_00_1_0001_00_0;
      MEMWB:     controls = 15'b00_00_01_0_0010_00_0;
      EXECUTER:  controls = 15'b10_00_00_0_0000_10_0;
      EXECUTEI:  controls = 15'b10_01_00_0_0000_10_0;
      ALUWB:     controls = 15'b00_00_00_0_0010_00_0;
      BEQ:       controls = 15'b10_00_00_0_0000_01_1;
      JAL:       controls = 15'b01_10_00_0_0100_00_0;
      MISALIGNED:controls = 15'b00_00_11_0_1000_00_0;  // ResultSrc=11 select mtvec, PCUpdate=1
      default:   controls = 15'bxx_xx_xx_x_xxxx_xx_x;
    endcase

  assign {ALUSrcA, ALUSrcB, ResultSrc, AdrSrc, IRWrite, PCUpdate_int,
          RegWrite, MemWrite, ALUOp, Branch} = controls;

  assign PCUpdate = PCUpdate_int;

  // Exception signals: only in MISALIGNED state
  assign CauseWrite = (state == MISALIGNED);
  assign EPCWrite   = (state == MISALIGNED);

endmodule
