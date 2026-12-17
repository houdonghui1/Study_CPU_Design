//============================================================================
// soc_ram.sv -- data RAM for the single-cycle RV32I CPU
//
// Asynchronous read / synchronous write, mapped onto distributed RAM so the
// CPU gets read data in the same cycle it drives the address (the CPU has no
// wait-state capability).
//============================================================================
`timescale 1ns / 1ps

module soc_ram #(
    parameter integer WORDS = 256                   // 1 KiB
) (
    input  wire        clk,
    input  wire        we,
    input  wire [31:0] addr,
    input  wire [31:0] wdata,
    output wire [31:0] rdata
);

    localparam integer IDXW = (WORDS > 1) ? $clog2(WORDS) : 1;

    (* ram_style = "distributed" *) reg [31:0] mem [0:WORDS-1];

    wire [IDXW-1:0] idx = addr[IDXW+1:2];

    integer i;
    initial begin
        for (i = 0; i < WORDS; i = i + 1)
            mem[i] = 32'h0000_0000;
    end

    assign rdata = mem[idx];

    always @(posedge clk) begin
        if (we)
            mem[idx] <= wdata;
    end

endmodule