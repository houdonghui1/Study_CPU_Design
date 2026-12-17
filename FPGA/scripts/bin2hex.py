#!/usr/bin/env python3
"""Convert a little-endian RISC-V binary into a $readmemh image (one 32-bit
word per line), padded with NOP (0x00000013) up to the ROM size."""
import sys

NOP = 0x00000013
ROM_WORDS = 1024


def main():
    if len(sys.argv) != 3:
        sys.exit("usage: bin2hex.py <input.bin> <output.hex> [rom_words]")
    src, dst = sys.argv[1], sys.argv[2]
    words_total = int(sys.argv[3]) if len(sys.argv) > 3 else ROM_WORDS

    with open(src, "rb") as f:
        data = f.read()

    if len(data) % 4:
        data += b"\x00" * (4 - len(data) % 4)

    words = [int.from_bytes(data[i:i + 4], "little") for i in range(0, len(data), 4)]

    if len(words) > words_total:
        sys.exit("error: program is %d words, ROM holds %d" % (len(words), words_total))

    words += [NOP] * (words_total - len(words))

    with open(dst, "w") as f:
        f.write("\n".join("%08x" % w for w in words) + "\n")

    print("%s: %d program words -> %d ROM words" % (dst, len(data) // 4, words_total))


if __name__ == "__main__":
    main()
