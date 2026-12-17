//============================================================================
// soc_rom.sv -- instruction ROM for the single-cycle RV32I CPU
//
// Asynchronous read (distributed ROM) so the single-cycle CPU can fetch an
// instruction in the same cycle it drives PC.  Contents are loaded at
// elaboration/synthesis time from an Intel-HEX style file (one 32-bit word
// per line, most significant byte first, which is what $readmemh expects).
//============================================================================
`timescale 1ns / 1ps

module soc_rom #(
    parameter integer WORDS     = 1024,             // 4 KiB
    parameter         INIT_FILE = "rom_init.hex"
) (
    input  wire [31:0] addr,
    output wire [31:0] rdata
);

    localparam integer IDXW = (WORDS > 1) ? $clog2(WORDS) : 1;

    (* rom_style = "distributed" *) reg [31:0] mem [0:WORDS-1];

    integer i;
    initial begin
        for (i = 0; i < WORDS; i = i + 1)
            mem[i] = 32'h0000_0013;                 // NOP (addi x0,x0,0)
        $readmemh(INIT_FILE, mem);
    end

    assign rdata = mem[addr[IDXW+1:2]];

endmodule