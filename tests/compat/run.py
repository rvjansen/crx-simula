"""Compile the corpus and run only examples with reviewed output checks."""
from pathlib import Path
import re
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]


def bottles():
    text = ""
    for n in range(99, 0, -1):
        text += f"{n} BOTTLE(S) OF BEER ON THE WALL, {n} BOTTLE(S) OF BEER\n"
        text += f"TAKE ONE DOWN, PASS IT AROUND, {n-1:{len(str(n))}} BOTTLE(S) OF BEER ON THE WALL.\n\n"
    return (text + "1 BOTTLE OF BEER ON THE WALL, ONE BOTTLE OF BEER.\n"
            "TAKE ONE DOWN, PASS IT AROUND, NO MORE BOTTLES OF BEER ON THE WALL.\n")


def table():
    columns = range(1, 13)
    text = "    " + "".join(f"{n:4}" for n in columns) + "\n   +" + "-" * 48 + "\n"
    for i in columns:
        text += f"{i:3}|" + "".join(f"{i*j:4}" if j >= i else "    " for j in columns) + "\n"
    return text


def christmas():
    source = (HERE / "sources/the-twelve-days-of-christmas.simula").read_text()
    days = re.findall(r'days\(\d+\)\s*:- "(.*?)"', source)
    gifts = re.findall(r'gifts\(\d+\)\s*:- "(.*?)"', source)
    assert len(days) == len(gifts) == 12
    return "".join(f"On the {day} day of Christmas, my true love sent to me:\n"
                   + "\n".join(gifts[i::-1]) + "\n\n" for i, day in enumerate(days))


expected = {
    "99-bottles-of-beer-2": bottles(),
    "conditional-structures-1": "i 1\n 1 2 : i<j\nj=    2\n",
    "empty-program": "",
    "hello-world-line-printer": "Hello World!\n",
    "hello-world-text": "Hello world!\n",
    "loops-downward-for": "".join(f"{n:2}\n" for n in range(10, -1, -1)),
    "loops-for-with-a-specified-step": "".join(f"{n:5}" for n in range(5, 26, 5)),
    "loops-for": "".join("*" * n + "\n" for n in range(1, 6)),
    "loops-while": "".join(f"{n:5}" for n in (1024, 511, 254, 126, 62, 30, 14, 6, 2)),
    "multiplication-tables": table(),
    "the-twelve-days-of-christmas": christmas(),
}


def check(source, work):
    result = subprocess.run(["rxvm", ROOT / "build/simula.rxbin", "-a", source],
                            capture_output=True, cwd=work, timeout=10)
    if result.returncode:
        message = result.stdout.decode(errors="replace").strip()
        if result.returncode != 1 or not message.startswith("Line "):
            raise RuntimeError(f"{source.name}: compiler failure {result!r}")
        return "rejected", " ".join(message.split())
    (work / "program.rxas").write_bytes(result.stdout)
    subprocess.run(["rxas", "program"], cwd=work, timeout=10, check=True)
    if source.stem not in expected:
        return "assembled", "Needs an output check"
    actual = subprocess.run(["rxvm", "program.rxbin"], cwd=work, timeout=10,
                            check=True, stdin=subprocess.DEVNULL,
                            stdout=subprocess.PIPE, text=True).stdout
    if actual != expected[source.stem]:
        raise RuntimeError(f"{source.name}: unexpected output {actual[:150]!r}")
    return "passed", "-"


report = ROOT / "build/compatibility.tsv"
sources = sorted((HERE / "sources").glob("*.simula"))
missing = expected.keys() - {p.stem for p in sources}
if missing:
    sys.exit(f"Missing test cases: {missing}")
counts = {"passed": 0, "assembled": 0, "rejected": 0}
with report.open("w", encoding="utf-8") as out:
    print("source", "status", "diagnostic", sep="\t", file=out)
    for source in sources:
        with tempfile.TemporaryDirectory() as work:
            status, diagnostic = check(source, Path(work))
        counts[status] += 1
        print(source.name, status, diagnostic, sep="\t", file=out)
        if source.stem in expected and status != "passed":
            print(source.name, diagnostic, file=sys.stderr)
print(len(sources), "sources:", counts, report)
if counts["passed"] != len(expected):
    sys.exit(1)
