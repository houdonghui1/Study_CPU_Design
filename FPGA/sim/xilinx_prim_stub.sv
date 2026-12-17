`timescale 1ns / 1ps
//============================================================================
// xilinx_prim_stub.sv -- behavioural stand-ins for the Xilinx primitives that
//                        the RTL instantiates
//
// This file exists only so that a plain Verilog simulator (VCS, Xcelium, ...)
// can elaborate the design without the Xilinx UNISIM simulation libraries.
// It is NOT part of the Vivado project: scripts/build.tcl globs its sources
// from rtl/ only, so nothing here ever reaches synthesis.
//
// BUFGCE_DIV is the only Xilinx primitive used by the SoC (soc_top.sv, clock
// divider 200 MHz -> 50 MHz).  The model divides by counting rising and
// falling edges of I, which reproduces the 50 % duty cycle that the real
// even-divide BUFGCE_DIV produces.
//============================================================================
module BUFGCE_DIV #(
    parameter integer BUFGCE_DIVIDE = 1,        // 1..8
    parameter         IS_CE_INVERTED = 1'b0,
    parameter         IS_CLR_INVERTED = 1'b0,
    parameter         IS_I_INVERTED  = 1'b0
) (
    input  wire I,
    input  wire CE,
    input  wire CLR,
    output reg  O
);

    wire i_int  = I   ^ IS_I_INVERTED;
    wire ce_int = CE  ^ IS_CE_INVERTED;
    wire clr_int = CLR ^ IS_CLR_INVERTED;

    // Toggling O every BUFGCE_DIVIDE input edges gives
    //   period(O) = BUFGCE_DIVIDE * period(I)
    // and works for odd divides too, where a half period is a non-integer
    // number of input periods.
    localparam integer EDGES = (BUFGCE_DIVIDE < 1) ? 1 : BUFGCE_DIVIDE;
    localparam integer CNTW  = (EDGES > 1) ? $clog2(EDGES) : 1;

    reg [CNTW-1:0] cnt;

    always @(i_int or posedge clr_int) begin
        if (clr_int) begin
            O   <= 1'b0;
            cnt <= {CNTW{1'b0}};
        end else if (ce_int) begin
            if (cnt == EDGES - 1) begin
                cnt <= {CNTW{1'b0}};
                O   <= ~O;
            end else begin
                cnt <= cnt + 1'b1;
            end
        end
    end

endmodule