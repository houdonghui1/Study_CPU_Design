`timescale 1ns / 1ps
//============================================================================
// soc_top.sv
//
// Single-cycle RV32I SoC for the KU060 board.
//
//   CLK (200 MHz) --[ /4 ]--> clk (50 MHz)
//
//   +-------------+   PC     +----------+
//   |             |--------->| soc_rom  |----> Instr
//   | riscvsingle |          +----------+
//   |   (RV32I)   |  ALUResult / MemWrite / WriteData
//   |             |---------+-------------------+
//   +-------------+         |                   |
//        ^                  v                   v
//        |            +-----------+      +--------------+
//     ReadData <------| read mux  |<-----|   ahb_bus    |
//                     +-----------+      +--------------+
//                          ^                    |  AHB-Lite
//                     +-----------+             v
//                     |  soc_ram  |      +--------------+
//                     +-----------+      |  ahb_uart    |--> TXD
//                                        +--------------+
//                                               |
//                                        cmsdk_ahb_to_apb
//                                               |
//                                           uart_top (APB)
//
// ROM : 0x0000_0000 .. 0x0000_0FFF  4 KiB, reset vector at 0x0
// RAM : 0x1000_0000 .. 0x1000_03FF  1 KiB
// UART: 0x4000_1000 .. 0x4000_101F  115200 8N1 (posted reads)
//============================================================================
module soc_top #(
    parameter integer ROM_WORDS = 1024,               // 4 KiB instruction ROM
    parameter integer RAM_WORDS = 256,                // 1 KiB data RAM
    parameter         ROM_INIT  = "rom_init.hex"      // $readmemh image
) (
    input  wire CLK,      // 200 MHz board clock (pin D24)
    input  wire RSTN,     // active-low push button (pin AN9)
    output wire TXD,      // UART TX (pin AD10)
    input  wire RXD       // UART RX (pin AE10)
);

    // ------------------------------------------------------------------
    // Clock generation: 200 MHz / 4 = 50 MHz
    //   PE_CTRL clkdiv=29, oversampling=15  ->  50e6/(29*15) = 114.94 kBaud
    //
    // The divider lives inside the clock buffer so that both edges of the
    // divided clock reach the fabric through the global clock network.  A
    // fabric flip-flop divider would instead be routed as a normal net, which
    // puts several hundred ps of skew between the two clock roots and eats the
    // hold margin.
    // ------------------------------------------------------------------
    wire clk;
    BUFGCE_DIV #(
        .BUFGCE_DIVIDE (4),
        .IS_CE_INVERTED(1'b0),
        .IS_CLR_INVERTED(1'b0),
        .IS_I_INVERTED(1'b0)
    ) u_bufg_clk (
        .I   (CLK),
        .CE  (1'b1),
        .CLR (~RSTN),
        .O   (clk)
    );

    // ------------------------------------------------------------------
    // Reset: asynchronous assert, synchronous release in the clk domain
    // ------------------------------------------------------------------
    reg [1:0] rst_sync;
    always @(posedge clk or negedge RSTN) begin
        if (!RSTN) rst_sync <= 2'b00;
        else       rst_sync <= {rst_sync[0], 1'b1};
    end

    wire reset = ~rst_sync[1];       // riscvsingle uses active-high reset

    // ------------------------------------------------------------------
    // CPU
    // ------------------------------------------------------------------
    wire [31:0] pc;
    wire [31:0] instr;
    wire [31:0] alu_result;
    wire [31:0] write_data;
    wire [31:0] read_data;
    wire        mem_write;

    // The core has no MemRead output, so decode the load opcode directly.
    // Without this the bus cannot tell a real load from an ordinary ALU result.
    wire        mem_read = (instr[6:0] == 7'b0000_011);   // lw

    riscvsingle u_cpu (
        .clk       (clk),
        .reset     (reset),
        .PC        (pc),
        .Instr     (instr),
        .MemWrite  (mem_write),
        .ALUResult (alu_result),
        .WriteData (write_data),
        .ReadData  (read_data)
    );

    // ------------------------------------------------------------------
    // Instruction ROM (closely coupled, asynchronous read)
    // ------------------------------------------------------------------
    soc_rom #(
        .WORDS     (ROM_WORDS),
        .INIT_FILE (ROM_INIT)
    ) u_rom (
        .addr  (pc),
        .rdata (instr)
    );

    // ------------------------------------------------------------------
    // Data bus decoder / read mux
    // ------------------------------------------------------------------
    wire        ram_sel;
    wire [31:0] ram_addr;
    wire [31:0] ram_rdata;

    wire        uart_hsel;
    wire [31:0] uart_haddr;
    wire [1:0]  uart_htrans;
    wire        uart_hwrite;
    wire [31:0] uart_hwdata;
    wire [31:0] uart_hrdata;

    ahb_bus u_bus (
        .m_addr      (alu_result),
        .m_write     (mem_write),
        .m_read      (mem_read),
        .m_wdata     (write_data),
        .m_rdata     (read_data),
        .ram_sel     (ram_sel),
        .ram_addr    (ram_addr),
        .ram_rdata   (ram_rdata),
        .uart_hsel   (uart_hsel),
        .uart_haddr  (uart_haddr),
        .uart_htrans (uart_htrans),
        .uart_hwrite (uart_hwrite),
        .uart_hwdata (uart_hwdata),
        .uart_hrdata (uart_hrdata)
    );

    // ------------------------------------------------------------------
    // Data RAM
    // ------------------------------------------------------------------
    soc_ram #(
        .WORDS (RAM_WORDS)
    ) u_ram (
        .clk   (clk),
        .we    (mem_write & ram_sel),
        .addr  (ram_addr),
        .wdata (write_data),
        .rdata (ram_rdata)
    );

    // ------------------------------------------------------------------
    // UART peripheral on the AHB-Lite bus
    // ------------------------------------------------------------------
    wire uart_tx_oen;
    wire uart_rx_oen;
    wire uart_int;

    ahb_uart #(
        .DEPTH (64),
        .AW    (6)
    ) u_uart_bridge (
        .hclk       (clk),
        .hresetn    (~reset),
        .s_hsel     (uart_hsel),
        .s_haddr    (uart_haddr),
        .s_htrans   (uart_htrans),
        .s_hwrite   (uart_hwrite),
        .s_hwdata   (uart_hwdata),
        .s_hreadyout(),
        .s_hrdata   (uart_hrdata),
        .s_hresp    (),
        .uart_tx    (TXD),
        .uart_tx_oen(uart_tx_oen),
        .uart_rx    (RXD),
        .uart_rx_oen(uart_rx_oen),
        .uart_int   (uart_int)
    );

endmodule
