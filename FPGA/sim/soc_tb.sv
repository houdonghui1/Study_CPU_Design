`timescale 1ns / 1ps
//============================================================================
// soc_tb.sv - self-checking testbench for the Hello World SoC
//
//   * generates the 200 MHz board clock and an active-low reset
//   * instantiates soc_top
//   * decodes TXD with a software UART receiver that is independent of the
//     DUT's baud generator (115200 8N1, samples at mid-bit)
//   * compares the received string against "Hello World!\r\n"
//============================================================================
module soc_tb;

    localparam integer BIT      = 8681;    // 1/115200 s = 8.6806 us
    localparam integer NCHARS   = 14;      // "Hello World!\r\n"
    localparam integer TIMEOUT  = 20_000_000;  // 20 ms

    reg  CLK  = 1'b0;
    reg  RSTN = 1'b0;
    wire TXD;

    always #2.5 CLK = ~CLK;                // 200 MHz board clock

    soc_top #(
        .ROM_WORDS (1024),
        .RAM_WORDS (256),
        .ROM_INIT  ("rom_init.hex")
    ) dut (
        .CLK  (CLK),
        .RSTN (RSTN),
        .TXD  (TXD),
        .RXD  (1'b1)
    );

    // ------------------------------------------------------------------
    // Reference UART receiver: start bit, 8 data bits (LSB first), stop bit
    // ------------------------------------------------------------------
    integer   errors = 0;
    string    received = "";
    reg [7:0] expected [0:NCHARS-1];

    task automatic uart_recv_byte(output reg [7:0] data);
        integer b;
        begin
            @(negedge TXD);                // start bit
            #(BIT/2);                      // middle of the start bit
            if (TXD !== 1'b0) begin
                $display("[%0t] ERROR: start bit not low", $time);
                errors = errors + 1;
            end
            #(BIT);                        // first data bit
            for (b = 0; b < 8; b = b + 1) begin
                data[b] = TXD;
                #(BIT);
            end
            if (TXD !== 1'b1) begin        // now in the middle of the stop bit
                $display("[%0t] ERROR: stop bit not high", $time);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        expected[0]  = "H"; expected[1]  = "e"; expected[2]  = "l";
        expected[3]  = "l"; expected[4]  = "o"; expected[5]  = " ";
        expected[6]  = "W"; expected[7]  = "o"; expected[8]  = "r";
        expected[9]  = "l"; expected[10] = "d"; expected[11] = "!";
        expected[12] = 8'h0D; expected[13] = 8'h0A;
    end

    initial begin
        integer n;
        reg [7:0] ch;

`ifdef FSDB
        $fsdbDumpfile("soc_tb.fsdb");
        $fsdbDumpvars(0, soc_tb, "+all");
`else
        if ($test$plusargs("dump")) begin
            $dumpfile("soc_tb.vcd");
            $dumpvars(0, soc_tb);
        end
`endif

        RSTN = 1'b0;
        repeat (20) @(posedge CLK);
        RSTN = 1'b1;
        $display("[%0t] reset released", $time);

        for (n = 0; n < NCHARS; n = n + 1) begin
            uart_recv_byte(ch);
            received = $sformatf("%s%c", received, ch);
            if (ch !== expected[n]) begin
                $display("[%0t] MISMATCH char %0d: got 0x%02h '%c', expected 0x%02h '%c'",
                         $time, n, ch, ch, expected[n], expected[n]);
                errors = errors + 1;
            end else begin
                $display("[%0t] char %0d = 0x%02h '%c'", $time, n, ch, ch);
            end
        end

        // The firmware rebuilds PE_CTRL by reading it back through the posted
        // read path and stores the result in RAM[0], so RAM[0] proves that the
        // UART read datapath is live.
        $display("--------------------------------------------------");
        $display("received : \"%s\"", received);
        if (dut.u_ram.mem[0] !== 32'h01DF_0001) begin
            $display("MISMATCH posted read: RAM[0] = 0x%08h, expected 0x01DF0001",
                     dut.u_ram.mem[0]);
            errors = errors + 1;
        end else begin
            $display("posted read PE_CTRL = 0x%08h OK", dut.u_ram.mem[0]);
        end
        if (errors == 0)
            $display("RESULT: PASS - Hello World! received at 115200 8N1");
        else
            $display("RESULT: FAIL - %0d error(s)", errors);
        $display("--------------------------------------------------");
        $finish;
    end

    initial begin
        #TIMEOUT;
        $display("RESULT: FAIL - timeout waiting for UART output");
        $finish;
    end

endmodule
