// CSR Register File
// 12-bit CSR address, 32-bit data
// Single read/write port: reads old CSR value (CSROld), writes new value (CSRNew = CSROld | rs1)
module csr_regfile(input  logic        clk,
                  input  logic        CSRWrite,       // write enable
                  input  logic [11:0] CSRAddr,         // CSR address (instr[31:20])
                  input  logic [31:0] CSRWriteData,   // data to OR with CSR (rs1)
                  output logic [31:0] CSROld);         // old CSR value (for rd)

  // CSR registers (simplified: only a few implemented)
  // Address mapping (simplified for this implementation):
  //   0x300: mstatus
  //   0x305: mtvec
  //   0x340: mscratch
  //   0x341: mepc
  //   0x342: mcause
  logic [31:0] mstatus;
  logic [31:0] mtvec_csr;
  logic [31:0] mscratch;
  logic [31:0] mepc_csr;
  logic [31:0] mcause_csr;

  // Read logic (combinational)
  always_comb
    case(CSRAddr)
      12'h300:    CSROld = mstatus;
      12'h305:    CSROld = mtvec_csr;
      12'h340:    CSROld = mscratch;
      12'h341:    CSROld = mepc_csr;
      12'h342:    CSROld = mcause_csr;
      default:    CSROld = 32'h0;
    endcase

  // Write logic: CSR <- CSR | rs1 (csrrs semantics)
  always_ff @(posedge clk)
    if (CSRWrite)
      case(CSRAddr)
        12'h300:    mstatus    <= mstatus    | CSRWriteData;
        12'h305:    mtvec_csr  <= mtvec_csr  | CSRWriteData;
        12'h340:    mscratch   <= mscratch   | CSRWriteData;
        12'h341:    mepc_csr   <= mepc_csr   | CSRWriteData;
        12'h342:    mcause_csr <= mcause_csr | CSRWriteData;
        default:    ; // do nothing for unimplemented CSRs
      endcase

endmodule
