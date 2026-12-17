`timescale 1ns / 1ps
//============================================================================
// ahb_uart.sv
//
// AHB-Lite slave wrapper around the APB UART.
//
// The single-cycle RV32I core has no notion of HREADY: it performs a load or a
// store in exactly one clock cycle and never stalls.  An AHB->APB bridge,
// however, needs three cycles to complete a transfer and ignores requests that
// arrive while it is busy.  This module therefore captures every CPU access
// into a small transaction queue (zero wait states) and replays the queued
// transfers into the bridge one after another in the background.
//
// Read semantics ("posted read")
// ------------------------------
// A CPU load completes in one cycle, so it can never observe the result of the
// transfer it just issued.  Instead PRDATA is captured into RD_DATA when a
// replayed read finishes, and S_HRDATA always returns the value captured by the
// *most recently completed* UART read.  Firmware therefore reads twice:
//
//     lw  x5, 4(x1)     # posted read #1 -> x5 is stale
//     <delay >= 8 cycles>
//     lw  x5, 4(x1)     # posted read #2 -> x5 = result of read #1
//
// This gives firmware a genuine read path to the UART registers (TOP_CTRL,
// PE_CTRL, FIFO_STA, RX_DATA, ...) and, as a side effect, keeps the whole RX
// datapath alive so the RXD pin is not trimmed away.
//
// Queue entry = {is_write, addr[19:0], data[31:0]} so the full 32-bit APB
// address can be reconstructed as {12'h400, addr[19:0]}.
//============================================================================
module ahb_uart #(
    parameter integer DEPTH = 64,   // transaction queue depth (power of two)
    parameter integer AW    = 6     // log2(DEPTH)
) (
    input  wire        hclk,
    input  wire        hresetn,

    // ---- AHB-Lite slave port (driven by the CPU side) ----
    input  wire        s_hsel,
    input  wire [31:0] s_haddr,
    input  wire [1:0]  s_htrans,
    input  wire        s_hwrite,
    input  wire [31:0] s_hwdata,
    output wire        s_hreadyout,
    output wire [31:0] s_hrdata,
    output wire        s_hresp,

    // ---- UART pins ----
    output wire        uart_tx,
    output wire        uart_tx_oen,
    input  wire        uart_rx,
    output wire        uart_rx_oen,
    output wire        uart_int
);

    // ------------------------------------------------------------------
    // Transaction queue
    // ------------------------------------------------------------------
    localparam integer EW  = 53;   // {is_write, addr[19:0], data[31:0]}
    localparam integer OFF = 32;   // data field lsb position

    reg [EW-1:0] q_mem [0:DEPTH-1];
    reg [AW-1:0] q_wptr;
    reg [AW-1:0] q_rptr;
    reg [AW:0]   q_cnt;

    wire q_full  = (q_cnt == DEPTH);
    wire q_empty = (q_cnt == {(AW+1){1'b0}});

    wire [EW-1:0] q_top  = q_mem[q_rptr];
    wire          q_write = q_top[EW-1];
    wire [19:0]   q_addr  = q_top[EW-2:OFF];
    wire [31:0]   q_data  = q_top[OFF-1:0];

    // CPU access accepted with zero wait states (load or store)
    wire push = s_hsel & s_htrans[1] & ~q_full;

    // ------------------------------------------------------------------
    // Local AHB master: replays the queue head into the APB bridge
    // ------------------------------------------------------------------
    localparam ST_IDLE = 1'b0;
    localparam ST_DATA = 1'b1;

    reg        st;
    wire       bridge_hready;              // HREADYOUT of the AHB->APB bridge

    // Address phase is issued directly from ST_IDLE (one transfer at a time)
    wire       m_start  = (st == ST_IDLE) & ~q_empty;
    wire       m_hsel   = m_start | (st == ST_DATA);
    wire [1:0] m_htrans = m_start ? 2'b10 : 2'b00;   // NONSEQ / IDLE
    wire [31:0] m_haddr = {12'h400, q_addr};
    wire [31:0] m_hwdata = q_data;
    wire       m_hwrite  = q_write;

    wire       pop = (st == ST_DATA) & bridge_hready;

    always @(posedge hclk or negedge hresetn) begin
        if (!hresetn) begin
            st <= ST_IDLE;
        end else begin
            case (st)
                ST_IDLE: if (!q_empty) st <= ST_DATA;
                ST_DATA: if (bridge_hready) st <= ST_IDLE;
                default: st <= ST_IDLE;
            endcase
        end
    end

    always @(posedge hclk or negedge hresetn) begin
        if (!hresetn) begin
            q_wptr <= {AW{1'b0}};
            q_rptr <= {AW{1'b0}};
            q_cnt  <= {(AW+1){1'b0}};
        end else begin
            if (push) begin
                q_mem[q_wptr] <= {s_hwrite, s_haddr[19:0], s_hwdata};
                q_wptr        <= q_wptr + 1'b1;
            end
            if (pop) begin
                q_rptr <= q_rptr + 1'b1;
            end
            if (push & ~pop)
                q_cnt <= q_cnt + 1'b1;
            else if (pop & ~push)
                q_cnt <= q_cnt - 1'b1;
        end
    end

    // ------------------------------------------------------------------
    // AHB -> APB bridge
    // ------------------------------------------------------------------
    wire [31:0] paddr;
    wire        pwrite;
    wire        psel;
    wire        penable;
    wire [31:0] pwdata;
    wire [31:0] prdata;
    wire [31:0] bridge_hrdata;

    cmsdk_ahb_to_apb #(
        .ADDRWIDTH      (32),
        .REGISTER_RDATA (0),
        .REGISTER_WDATA (0)
    ) u_ahb2apb (
        .HCLK      (hclk),
        .HRESETn   (hresetn),
        .PCLKEN    (1'b1),
        .HSEL      (m_hsel),
        .HADDR     (m_haddr),
        .HTRANS    (m_htrans),
        .HSIZE     (3'b010),      // word
        .HPROT     (4'b0011),
        .HWRITE    (m_hwrite),
        .HREADY    (1'b1),          // no other master: bus is always ready
        .HWDATA    (m_hwdata),
        .HREADYOUT (bridge_hready),
        .HRDATA    (bridge_hrdata),
        .HRESP     (),
        .PADDR     (paddr),
        .PENABLE   (penable),
        .PWRITE    (pwrite),
        .PSTRB     (),
        .PPROT     (),
        .PWDATA    (pwdata),
        .PSEL      (psel),
        .APBACTIVE (),
        .PRDATA    (prdata),
        .PREADY    (1'b1),
        .PSLVERR   (1'b0)
    );

    // ------------------------------------------------------------------
    // UART
    // ------------------------------------------------------------------
    uart_top u_uart (
        .module_clk    (hclk),
        .module_rstn   (hresetn),
        .uart_tx       (uart_tx),
        .uart_tx_oen   (uart_tx_oen),
        .uart_rx       (uart_rx),
        .uart_rx_oen   (uart_rx_oen),
        .reg_clk       (hclk),
        .reg_rstn      (hresetn),
        .paddr         (paddr),
        .pwrite        (pwrite),
        .psel          (psel),
        .penable       (penable),
        .pwdata        (pwdata),
        .prdata        (prdata),
        .uart_int_line (uart_int)
    );

    // ------------------------------------------------------------------
    // Posted read data: latch PRDATA of the last completed UART read
    //
    // PRDATA is sampled one cycle early (during the APB SETUP phase) because
    // uart_apb_cfg pops the RX FIFO on its reg_rd strobe, which is asserted in
    // SETUP.  Registering PRDATA keeps RX_DATA coherent with the pop.
    // ------------------------------------------------------------------
    reg [31:0] prdata_d1;
    reg [31:0] rd_data;

    always @(posedge hclk or negedge hresetn) begin
        if (!hresetn) prdata_d1 <= 32'h0000_0000;
        else          prdata_d1 <= prdata;
    end

    always @(posedge hclk or negedge hresetn) begin
        if (!hresetn)
            rd_data <= 32'h0000_0000;
        else if (pop & ~q_write)
            rd_data <= prdata_d1;
    end

    // ------------------------------------------------------------------
    // CPU side: never stall
    // ------------------------------------------------------------------
    assign s_hreadyout = 1'b1;
    assign s_hrdata    = rd_data;
    assign s_hresp     = 1'b0;

endmodule
