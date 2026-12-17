`timescale 1ns / 1ps
//============================================================================
// ahb_bus.sv
//
// Address decoder + read-data mux for the single-cycle SoC.
//
// The core completes a data access in exactly one clock cycle, so this block is
// purely combinational: it turns the CPU's {ALUResult, MemWrite, MemRead,
// WriteData} into an AHB-Lite transfer towards the UART slave, and selects the
// read-data source for the current address.
//
// Address map
//   0x0000_0000 - 0x0000_0FFF  ROM   (4 KiB, instruction fetch only)
//   0x1000_0000 - 0x1000_03FF  RAM   (1 KiB, closely coupled)
//   0x4000_1000 - 0x4000_1FFF  UART  (AHB-Lite slave -> AHB/APB bridge)
//============================================================================
module ahb_bus (
    // ---- CPU data port (address/data valid for a single cycle) ----
    input  wire [31:0] m_addr,
    input  wire        m_write,
    input  wire        m_read,
    input  wire [31:0] m_wdata,
    output wire [31:0] m_rdata,

    // ---- RAM is closely coupled, decoded here ----
    output wire        ram_sel,
    output wire [31:0] ram_addr,
    input  wire [31:0] ram_rdata,

    // ---- UART slave, AHB-Lite ----
    output wire        uart_hsel,
    output wire [31:0] uart_haddr,
    output wire [1:0]  uart_htrans,
    output wire        uart_hwrite,
    output wire [31:0] uart_hwdata,
    input  wire [31:0] uart_hrdata
);

    wire uart_hit = (m_addr[31:12] == 20'h4_0001);
    wire ram_hit  = (m_addr[31:24] == 8'h10);

    // AHB-Lite address phase: only real load/store instructions generate a
    // peripheral transfer, so ordinary ALU results can never be mistaken for
    // a UART access.
    wire uart_access = (m_write | m_read) & uart_hit;

    assign uart_hsel   = uart_hit;
    assign uart_haddr  = m_addr;
    assign uart_htrans = uart_access ? 2'b10 : 2'b00;   // NONSEQ / IDLE
    assign uart_hwrite = m_write;
    assign uart_hwdata = m_wdata;

    assign ram_sel  = ram_hit;
    assign ram_addr = m_addr;

    assign m_rdata = ram_hit  ? ram_rdata  :
                     uart_hit ? uart_hrdata : 32'h0000_0000;

endmodule
