"""Run the Simula chapter from the publisher's verified dzseven archive."""
import hashlib
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import zipfile

ROOT = Path(__file__).resolve().parents[2]
BUILD = ROOT / "build"
ARCHIVE = BUILD / "dzseven.zip"
URL = "https://media.pragprog.com/titles/dzseven/code/dzseven-code.zip"
SHA256 = "dcd24137240ee9988ffa0d48a33624fd3a6fe6956caebc6bbc47b8b60f34d040"
LIBRARIES = {"animal", "point2d"}
LINKS = {"pets-1": "animal", "pets-2": "animal",
         "circle": "point2d", "point2d-test": "point2d"}


def verify(path):
    if hashlib.sha256(path.read_bytes()).hexdigest() != SHA256:
        raise ValueError(f"{path}: unexpected dzseven archive, verify the edition before use")


def sources():
    BUILD.mkdir(exist_ok=True)
    if not ARCHIVE.exists():
        with tempfile.TemporaryDirectory(dir=BUILD) as d:
            download = Path(d) / ARCHIVE.name
            subprocess.run(["curl", "-fsSL", "--proto", "=https", "--max-time", "90",
                            URL, "-o", download], check=True)
            verify(download)
            download.replace(ARCHIVE)
    verify(ARCHIVE)
    with zipfile.ZipFile(ARCHIVE) as z:
        return {Path(name).stem: z.read(name) for name in z.namelist()
                if re.fullmatch(r"code/simula/[a-z0-9-]+\.sim", name)}


def linked(name, originals):
    src = originals[name]
    if name not in LINKS:
        return src
    # CIM's separate compilation puts the declarations in the main block.
    # Point2d-test imports before BEGIN, the other three import inside it.
    lib = LINKS[name]
    pattern = rb"EXTERNAL CLASS " + lib.encode() + rb"\b[^;]*;"
    src, count = re.subn(pattern, b"", src, flags=re.I)
    if count != 1:
        raise ValueError(f"Unexpected class imports in {name}")
    return src.replace(b"BEGIN", b"BEGIN\n" + originals[lib], 1)


def compile_program(work, src):
    (work / "program.sim").write_bytes(src)
    for command in ([ROOT / "simc", "program.sim"], ["rxas", "program.rxas"]):
        subprocess.run(command, cwd=work, check=True, timeout=30)


def run(work, stdin=""):
    return subprocess.run(["rxvm", "program.rxbin"], cwd=work, input=stdin,
                          text=True, stdout=subprocess.PIPE, timeout=30, check=True).stdout


def equal(name, actual, expected):
    if actual != expected:
        raise AssertionError(f"{name}: expected {expected[:160]!r}, got {actual[:160]!r}")


def loop_output():
    rows = (range(8), range(8), [2**i for i in range(8)], [0, 1, 2, 3, 4, 32, 64, 128])
    return "".join("".join(f"{n:4}" for n in row) + "\n" for row in rows)


EXACT = {
    "hello": "Hello World!\n", "copy": "Hello, world!", "greet": "Hello, DZ!",
    "inspect": "Hello, world!\nGoodbye, world!\n", "loop": loop_output(),
    "swap": " 20 10", "prefixed": "123\n123\n", "fibonacci": "1346269\n"*2,
    "circle": f"{3.141538*100:7.3f}", "pets-1": "Bark\nMeow\n",
    "pets-2": "Bark\nMeow\nFish are silent\n",
}

# Seed-one regression baselines for this VM, not historical IBM transcripts.
SEEDED = {
    "counter": "".join(f"{n:2}{avg:10.3f}\n" for n, avg in enumerate(
        [21.134, 1.331, 1.033, 1.186, 1.003, 1.138, .996, 1.020, 1.013, .990], 1)),
    "hospital": (86, 86, "5.43", "0.33"),
    "hospital-diag": (93, 89, "32.18", "1.63"),
    "point2d-test": " -2.00 -2.00",
    "nim": "Alice 29 71\nBob   14 57\nAlice 31 26\nBob   15 11\nAlice  9  2\nBob    1  1\nAlice  1  0\nAlice lost\n",
}


def check_simulation(name, output, seeded):
    if name.startswith("hospital"):
        lines = output.splitlines()
        values = []
        for label, line in zip(("Patients arrived", "Patients discharged",
                                "Waiting time", "Queue length"), lines[-4:]):
            key, value = line.split(": ")
            equal(name, key, label)
            values.append(value)
        arrived, discharged = map(int, values[:2])
        if not 0 < discharged <= arrived or min(map(float, values[2:])) < 0:
            raise AssertionError(f"{name}: inconsistent statistics {values}")
        if name == "hospital-diag":
            equal(name, sum(line.endswith(" arrived") for line in lines), arrived)
            equal(name, sum(" taken" in line for line in lines), discharged)
        if seeded:
            equal(name, (arrived, discharged, *values[2:]), SEEDED[name])
        return
    if name == "nim":
        remaining = 100
        lines = output.splitlines()
        player = ""
        for turn, line in enumerate(lines[:-1]):
            player = ("Alice", "Bob  ")[turn % 2]
            equal(name, line[:5], player)
            taken = int(line[5:8])
            if not 1 <= taken <= remaining:
                raise AssertionError(f"Illegal Nim move: {line}")
            remaining -= taken
            equal(name, int(line[8:]), remaining)
        equal(name, remaining, 0)
        equal(name, lines[-1], player + " lost")
    elif name == "counter":
        rows = output.splitlines()
        equal(name, len(rows), 10)
        for i, row in enumerate(rows, 1):
            equal(name, int(row[:2]), i)
            if not float(row[2:]) > 0:
                raise AssertionError(row)
    elif name == "point2d-test":
        x, y = map(float, output.split())
        if not (-7 <= x <= 13 and -6 <= y <= 14):
            raise AssertionError(output)
    if seeded:
        equal(name, output, SEEDED[name])


def check(name, originals, work):
    src = linked(name, originals)
    compile_program(work, src)
    # Keep the clock-based binaries for interactive use. Seeded variants
    # and all output files stay in the disposable test directory.
    dest = BUILD / "seven" / name
    dest.mkdir(parents=True, exist_ok=True)
    for ext in ("sim", "rxas", "rxbin"):
        shutil.copyfile(work / f"program.{ext}", dest / f"{name}.{ext}")
    if name in EXACT:
        equal(name, run(work), EXACT[name])
    elif name == "goto":
        for line in ("Hello", "A B", "1234567890abc"):
            equal(name, run(work, line+"\n"), line[:10])
    elif name == "switch":
        for i, kind in enumerate(("bot", "human", "mutant")):
            equal(name, run(work, f"{i}\n"),
                  f"How many heads do you have? (0..2)\nYou are a {kind}.\n")
    elif name in ("copybinfile", "copytextfile"):
        extra = bytes(range(256)) if name == "copybinfile" else b"one\n\n  three  \n"
        for data in (src, extra, b""):
            (work / f"{name}.sim").write_bytes(data)
            equal(name, run(work), "")
            equal(name, (work / f"{name}.bak").read_bytes(), data)
    elif name in SEEDED:
        check_simulation(name, run(work), False)
        fixed = src.replace(b"Entier(ClockTime)", b"1")
        if fixed == src:
            raise ValueError(f"No clock seed in {name}")
        compile_program(work, fixed)
        check_simulation(name, run(work), True)
    else:
        raise ValueError(f"Missing test for {name}")


def main():
    originals = sources()
    raw = BUILD / "seven" / "originals"
    raw.mkdir(parents=True, exist_ok=True)
    for name, data in originals.items():
        (raw / f"{name}.sim").write_bytes(data)
    programs = sorted(originals.keys() - LIBRARIES)
    equal("program count", len(programs), 20)
    for name in programs:
        with tempfile.TemporaryDirectory(dir=BUILD) as tmp:
            check(name, originals, Path(tmp))
        print("PASS", name, flush=True)
    print("20 programs passed using 2 class libraries")


if __name__ == "__main__":
    main()
