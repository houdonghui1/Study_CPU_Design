#=============================================================================
# hello.S - "Hello World!" on the single-cycle RV32I SoC
#
# The core implements only: lw sw add sub and or xor sll srl slt
#                            addi beq bne jal
# There is NO lui / auipc / jalr, therefore:
#   * every constant is built with addi + slli + add
#   * the code is flat (no function calls)
#
# UART is at 0x4000_1000.  Because the core cannot absorb AHB wait states, UART
# accesses are queued by ahb_uart and replayed into the AHB/APB bridge in the
# background.  Writes are fire-and-forget; reads are "posted": a load returns
# the result of the *previous* UART read.  Read the same register twice, with a
# few cycles in between, to get a valid value.
#
# PE_CTRL  = 0x01DF_0001  ->  clkdiv = 29, oversampling = 15,
#                             8 data bits, no parity, 1 stop bit
#   50 MHz / (29 * 15) = 114.94 kBaud  (~115200, -0.05%)
# TOP_CTRL = 0x0000_0003 ->  update = 1, rx_enable = 1, all clear bits 0
#=============================================================================

    .section .text
    .globl  _start

# ---------------------------------------------------------------------------
# One character: build the byte, push it into the TX FIFO, then wait ~164 us.
# The delay keeps the 16-entry TX FIFO from overflowing (a character needs
# ~87 us at 115200 baud).
# ---------------------------------------------------------------------------
    .macro DELAY
    addi x8, x0, 2          # outer x 2
900:
    addi x7, x0, 2047       # inner x 2047, 2 cycles per iteration
901:
    addi x7, x7, -1
    bne  x7, x0, 901b
    addi x8, x8, -1
    bne  x8, x0, 900b
    .endm

    .macro SEND ch
    addi x6, x0, \ch
    sw   x6, 0(x1)          # TX_DATA
    DELAY
    .endm

_start:
    # ---- x1 = 0x4000_1000 (UART base) ------------------------------------
    addi x1, x0, 0x400
    slli x1, x1, 20         # 0x4000_0000
    addi x2, x0, 1
    slli x2, x2, 12         # 0x0000_1000
    add  x1, x1, x2         # 0x4000_1000

    # ---- x3 = 0x01DF_0001 (PE_CTRL) --------------------------------------
    addi x3, x0, 29
    slli x3, x3, 20         # clkdiv       = 29   -> bits [31:20]
    addi x4, x0, 15
    slli x4, x4, 16         # oversampling = 15   -> bits [19:16]
    add  x3, x3, x4
    addi x3, x3, 1          # data_bit     = 1 (8 bits) -> bits [1:0]

    sw   x3, 8(x1)          # PE_CTRL

    # ---- TOP_CTRL: latch the shadow registers into the UART core ---------
    # bit[1] = rx_enable, bit[0] = update
    addi x5, x0, 3
    sw   x5, 4(x1)          # TOP_CTRL: rx enabled + update = 1

    # ---- posted read-back of PE_CTRL (proves the read path works) --------
    # The first load only queues the read; the second returns its result.
    lw   x9, 8(x1)          # posted read #1 -> x9 is stale
    DELAY                   # let the queued read complete
    lw   x9, 8(x1)          # posted read #2 -> x9 = PE_CTRL

    addi x2, x0, 1
    slli x2, x2, 28         # x2 = 0x1000_0000 (RAM base)
    sw   x9, 0(x2)          # RAM[0] = PE_CTRL read-back, checked by the TB

    # ---- "Hello World!\r\n" ----------------------------------------------
    SEND 'H'
    SEND 'e'
    SEND 'l'
    SEND 'l'
    SEND 'o'
    SEND ' '
    SEND 'W'
    SEND 'o'
    SEND 'r'
    SEND 'l'
    SEND 'd'
    SEND '!'
    SEND 13                 # '\r'
    SEND 10                 # '\n'

    # ---- park forever -----------------------------------------------------
done:
    jal  x0, done
