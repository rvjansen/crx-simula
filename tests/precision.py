"""Measure cREXX arithmetic and optionally check IBM HFP on standalone Hercules.

Run from the repo root with python3 tests/precision.py [--hercules].
No input decks, disk images or book files are used.
"""
import argparse
from decimal import Decimal, localcontext
from fractions import Fraction
from pathlib import Path
import re
import shutil
import struct
import subprocess
import tempfile


def command(args, work):
    return subprocess.run(args, cwd=work, stdin=subprocess.DEVNULL,
                          stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                          check=True, text=True, timeout=20).stdout


def rxas(decimal, digits):
    # Load directly in each representation. Capture the difference before
    # converting to text, since FTOS alone can hide a nonzero residual.
    op, suffix = ("d", "d") if decimal else ("f", "")
    return f"""main() .locals=16
 setnumdgts {digits}
 load r1,-3.0{suffix}
 load r2,0.2{suffix}
 load r3,2.4{suffix}
 load r4,0
again:
 iadd r4,r4,1
 {op}add r1,r1,r2
 ilt r5,r4,27
 brt again,r5
 {op}lte r5,r1,r3
 iadd r4,r4,r5
 itos r4
 say r4
 {op}sub r6,r1,r3
 {op}tos r6
 say r6
 load r7,1.0{suffix}
 load r8,9007199254740992.0{suffix}
 {op}add r9,r8,r7
 {op}sub r10,r9,r8
 {op}tos r10
 say r10
 load r12,1048576.0{suffix}
 {op}add r13,r12,0.25{suffix}
 {op}sub r14,r13,r12
 {op}tos r14
 say r14
 {op}div r11,r7,7.0{suffix}
 {op}tos r11
 say r11
 exit 0
"""


def vm_runs(work):
    bindir = Path(shutil.which("rxvm")).resolve().parent
    providers = [("default", [])]
    for name in ("mc", "dfp128", "bcd370", "db"):
        plugin = bindir / f"rxvm_{name}_decimal.rxvmplugin"
        if plugin.exists():
            providers.append((name, ["-p", str(plugin.with_suffix(""))]))
    for decimal in (False, True):
        for digits in (7, 18, 34, 80):
            (work / "probe.rxas").write_text(rxas(decimal, digits))
            command(["rxas", "probe.rxas"], work)
            for name, options in providers:
                if not decimal and digits != 18 and options:
                    continue
                output = command(["rxvm", *options, "probe.rxbin"], work)
                rows, delta, unit, quarter, seventh = output.strip().splitlines()
                if decimal and name != "db":
                    with localcontext() as ctx:
                        ctx.prec = digits
                        if Decimal(seventh) != Decimal(1) / 7:
                            raise RuntimeError(f"{name} {digits} digits: unexpected 1/7 {seventh}")
                kind = "decimal" if decimal else "binary"
                print(f"{kind:8} {name:8} {digits:2} {rows:>4} {delta:>22} "
                      f"{unit:>4} {quarter:>7} {len(seventh.split('.')[1]):>5}")


def single():
    """Compare with rounding to IEEE binary32 on every store."""
    def f(x):
        return struct.unpack(">f", struct.pack(">f", x))[0]

    x = f(-3)
    for _ in range(27):
        x = f(x + f(0.2))
    delta = x - f(2.4)
    unit = f(f(2**53) + 1) - 2**53
    quarter = f(f(2**20) + .25) - 2**20
    print(f"IEEE32   model     - {27 + (delta <= 0):4} {delta:22.15g} "
          f"{int(unit):4} {quarter:7g}     -")


def decode(word):
    """Exact value of a finite System/370 short or long HFP word."""
    n = int(word, 16)
    bits = 4 * len(word) - 8
    sign = -1 if n >> (bits + 7) else 1
    exponent = ((n >> bits) & 127) - 64
    return sign * Fraction(n % (1 << bits), 1 << bits) * Fraction(16)**exponent


def hfp(digits):
    """Normalized addition for this probe's nonzero, in-range operands."""
    def exponent(x):
        x = abs(x)
        e = (x.numerator.bit_length() - x.denominator.bit_length()) // 4
        return e if x < Fraction(16)**e else e + 1

    def add(x, y):
        if not x or not y:
            return x + y
        # Align with a single hexadecimal guard digit and truncate toward zero.
        guard = Fraction(16)**(max(exponent(x), exponent(y)) - digits - 1)
        total = (int(x / guard) + int(y / guard)) * guard
        if not total:
            return total
        place = Fraction(16)**(exponent(total) - digits)
        return int(total / place) * place

    start, step, limit, large, one, small, fraction = [
        decode(word[:digits+2]) for word in WORDS
    ]
    values = [start]
    for _ in range(28):
        values.append(add(values[-1], step))
    unit = add(add(large, one), -large)
    quarter = add(add(small, fraction), -small)
    print(f"HFP{(digits+2)*4:<5} {'model':8} {'-':>2} "
          f"{sum(x <= limit for x in values):4} "
          f"{float(values[27] - limit):22.15g} {int(unit):4} {float(quarter):7g}     -")
    return values[1:] + [unit, quarter]


# -3, 0.2, 2.4, 2**53, 1, 2**20, 1/4. Short operands use the high word.
WORDS = ["C130000000000000", "4033333333333333", "4126666666666666",
         "4E20000000000000", "4110000000000000", "4610000000000000",
         "4040000000000000"]


def hercules(work, digits, expected):
    # EC restart and exception PSWs. No system configuration or guest OS.
    script = ["sysclear", "archlvl 370", "r 000=0008000000000500",
              "r 068=000A00000000DEAD", "r 140=000A000000000000"]
    for i, word in enumerate(WORDS):
        script.append(f"r {0x100+8*i:X}={word}")
    # RX instructions on FPR 0. LE/LD, AE/AD, STE/STD, SE/SD, LPSW.
    base = 0x70 if digits == 6 else 0x60
    code = [(base+8, 0x100)]
    for i in range(28):
        code.extend([(base+10, 0x108), (base, 0x300+8*i)])
    code.extend([(base+8, 0x118), (base+10, 0x120), (base+11, 0x118),
                 (base, 0x3E0), (base+8, 0x128), (base+10, 0x130),
                 (base+11, 0x128), (base, 0x3E8), (0x82, 0x140)])
    for i, (opcode, addr) in enumerate(code):
        script.append(f"r {0x500+4*i:X}={opcode:02X}00{addr:04X}")
    script.extend(["runtest 1", "r 300.F0", "quit"])
    (work / "probe.rc").write_text("\n".join(script)+"\n")
    log = command(["hercules", "-f", "none", "-r", "probe.rc", "-t"], work)
    if not re.search(r"disabled wait state 000A0000 00000000", log, re.I):
        raise RuntimeError("Hercules did not reach the completion PSW")
    memory = {}
    for address, words in re.findall(r"R:(000003[0-9A-F]0) +((?:[0-9A-F]{8} +){4})", log):
        data = "".join(words.split())
        for offset in (0, 8):
            start = offset * 2
            memory[int(address, 16)+offset] = data[start:start+digits+2]
    for i, value in enumerate(expected):
        word = memory.get(0x300+8*i)
        if not word or decode(word) != value:
            raise RuntimeError(f"Hercules mismatch at sample {i+1}: {word}, expected {value}")
    print(f"  Hercules verified all 28 sums and both cancellations, sum 27 = {memory[0x3D0]}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--hercules", action="store_true", help="run SDL Hercules in 370 mode")
    args = parser.parse_args()
    with tempfile.TemporaryDirectory() as tmp:
        work = Path(tmp)
        print("mode     provider dg rows           delta at #27 unit quarter 1/7dp")
        vm_runs(work)
        single()
        for width in (6, 14):
            reference = hfp(width)
            if args.hercules:
                hercules(work, width, reference)
