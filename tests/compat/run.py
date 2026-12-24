"""Compile the corpus and run only examples with reviewed output checks."""
from pathlib import Path
import calendar
import heapq
import itertools
import json
import math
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


def first_bottles():
    def phrase(n):
        return {0: "NO MORE BOTTLES", 1: "ONE BOTTLE"}.get(n, f"{n} BOTTLES") + " OF BEER"
    return "".join(f"{phrase(n)} ON THE WALL\n{phrase(n)}\nTAKE ONE DOWN, PASS IT AROUND\n"
                   f"{phrase(n-1)} ON THE WALL\n\n" for n in range(99, 0, -1))


def weekends():
    result = ""
    missing = []
    total = 0
    for year in range(1900, 2101):
        months = [name for month, name in enumerate(
            "JANUARY FEBRUARY MARCH APRIL MAY JUNE JULY AUGUST SEPTEMBER OCTOBER NOVEMBER DECEMBER".split(), 1)
            if calendar.monthrange(year, month) == (4, 31)]
        if months:
            result += f"\n{year} | " + ", ".join(months)
            total += len(months)
        else:
            missing.append(year)
    result += f"\nNR OF MONTH FOR 1900 TO 2100 THAT HAS FIVE WEEKENDS {total}\n\n"
    result += f"{len(missing)} YEARS DON'T HAVE MONTHS WITH FIVE WEEKENDS\n"
    for i, year in enumerate(missing, 1):
        result += f"{year} " + ("\n" if i % 8 == 0 else "")
    return result + "\n"


def logic_trace():
    result = ""
    for op in ("AND", "OR"):
        for x in "TF":
            for y in "TF":
                second = (x == "T") == (op == "AND")
                result += f"A({x}) {op} B({y}): A" + ("B" if second else "") + "\n"
    return result


def draws():
    state = 1
    def draw(lo, hi):
        nonlocal state
        state = (state * 5**13) % (2**32)
        return lo + ((state // 2) * (hi-lo+1)) // (2**31)
    return draw


def brackets():
    draw = draws()
    output = ""
    for _ in range(40):
        text = "".join("[]"[draw(0, 1)] for _ in range(draw(0, 10)))
        reduced = text
        while "[]" in reduced:
            reduced = reduced.replace("[]", "")
        output += (" NOT" if reduced else "    ") + " BALANCED: " + text + "\n"
    return output


def chaos():
    draw = draws()
    x, y = draw(0, 79), draw(0, 39)
    points = set()
    for _ in range(5000):
        vertex = draw(1, 3)
        if vertex == 1:
            x, y = x // 2, y // 2
        elif vertex == 2:
            x, y = 40 + int((40 - x) / 2), 40 - (40 - y) // 2
        else:
            x, y = 80 - (80 - x) // 2, y // 2
        points.add((x, y))
    return "".join("".join("X" if (x, y) in points else " " for x in range(80)) + "\n"
                   for y in range(40))


def until_ten():
    draw = draws()
    output = ""
    for _ in range(1000):
        n = draw(1, 20)
        output += f"{n:2}\n"
        if n == 10:
            return output
    raise AssertionError("RANDINT sequence never reached 10")


def brownian_tree():
    draw = draws()
    def point():
        return draw(0, 45), draw(0, 79)
    occupied = {point()}
    for _ in range(1000):
        x, y = point()
        while True:
            nx, ny = x + draw(-1, 1), y + draw(-1, 1)
            if not (0 <= nx < 46 and 0 <= ny < 80):
                x, y = point()
            elif (nx, ny) in occupied:
                occupied.add((x, y))
                break
            else:
                x, y = nx, ny
    return "".join("".join("*" if (x, y) in occupied else "." for y in range(80)) + "\n"
                   for x in range(46))


def kronecker(a, b, width):
    def matrix(rows):
        return "".join("[" + " ".join(f"{n:{width}}" for n in row) + "]\n" for row in rows)
    product = [[x*y for x in row for y in sub] for row in a for sub in b]
    return matrix(a) + "   *\n" + matrix(b) + "   =\n" + matrix(product) + "\n"


def rings():
    from itertools import product
    output = ""
    for low, high, unique in ((1,7,True), (3,9,True), (0,9,False)):
        values = range(low, high+1)
        solutions = []
        # Choose four entries. Equal sums determine the remaining three.
        for a,b,d,f in product(values, repeat=4):
            c, e, g = a-d, a+b-d-f, a+b-f
            row = (a,b,c,d,e,f,g)
            if all(x in values for x in row) and (not unique or len(set(row)) == 7):
                solutions.append(row)
        output += f"{len(solutions)}" + (" UNIQUE" if unique else "") + f" SOLUTIONS IN {low} TO {high}\n"
        if unique:
            output += "".join("[" + "".join(f"{n:2}" for n in row) + " ]\n" for row in sorted(solutions))
    return output


def village():
    state = 1

    def uniform():
        nonlocal state
        state = state * 5**13 % 2**32
        return state / 2**32

    def normal(mean, deviation):
        while True:
            x = 2 * uniform() - 1
            r = x*x + uniform()**2
            if 0 < r <= 1:
                return mean + deviation*x*math.sqrt(-2*math.log(uniform())/r)

    events, queue, lines = [], [], []
    health = dict.fromkeys(("John", "Jane", "Betty", "Sam"), 100)
    for name in health:
        heapq.heappush(events, (normal(60, 20), name, "hungry"))
    busy = False
    while events:
        t, name, event = heapq.heappop(events)
        if t >= 1440:
            break
        if event == "hungry":
            lines.append(f"{t:.2f}: {name} is hungry and requests the fishing rod.")
            queue.append((name, t))
        else:
            lines.append(f"{t:.2f}: {name} has caught a fish.")
            busy = False
        # A waiter runs immediately on surrender, before the next hunger draw.
        while queue and not busy:
            who, start = queue.pop(0)
            if t-start > 5:
                lines.append(f"{t:.2f}: {who} went hungry waiting for the rod.")
                health[who] = round(health[who] - 2*(t-start))
                if health[who] < 0:
                    lines.append(f"{t:.2f}: {who} starved to death waiting for the rod.")
                    continue
            busy = True
            lines.append(f"{t:.2f}: {who} is now fishing.")
            heapq.heappush(events, (t+max(0,normal(12, 4)), who, "caught"))
        if event == "caught":
            heapq.heappush(events, (t+max(0,normal(60, 20)), name, "hungry"))
    return "\n".join(lines)+"\n"


def philosophers():
    draw = draws()
    held, lines = set(), []

    def diner(i, left, right):
        prefix = f"PHILOSOPHER({i}) "
        sticks = [(left, "LEFT"), (right, "RIGHT")]
        while True:
            lines.append(prefix+"THINKING...")
            yield
            while not draw(0, 1):
                lines.append(prefix+"THINKING DEEPER...")
                yield
            for n, side in sticks:
                while n in held:
                    lines.append(prefix+f"WAITING FOR {side} CHOPSTICK({n}) ...")
                    yield
                held.add(n)
                lines.append(prefix+f"GRABBED {side} CHOPSTICK({n})")
            lines.append(prefix+"EATING...")
            while not draw(0, 1):
                yield
                lines.append(prefix+"STILL EATING...")
            for n, side in sticks:
                held.remove(n)
                lines.append(prefix+f"RELEASED {side} CHOPSTICK({n})")
            yield

    diners = []
    for i, (left, right) in enumerate([(2,1), (3,2), (4,3), (5,4), (5,1)], 1):
        lines.append(f"PHILOSOPHER(ID={i}, L={left}, R={right})")
        diners.append(diner(i, left, right))
    for _ in range(10):
        for d in diners:
            next(d)
    return "\n".join(lines)+"\n"


def coroutine_sieve():
    primes, lines = [], []
    for n in range(2, 12):
        sender = "GENERATE"
        for p in primes:
            lines.append(f"{sender} SENDS {n} TO FILTER({p})")
            sender = f"FILTER({p})"
            lines.append(f"{sender} RECEIVES {n}")
            if n % p == 0:
                break
        else:
            lines.append(f"{sender} SENDS {n}")
            lines.append(f"MAIN BLOCK RECEIVES {n}")
            primes.append(n)
    return "\n".join(lines)+"\n"


def year_grid():
    lines = ["1969".rjust(42), ""]
    cal = calendar.Calendar(6)
    for first in range(1, 13, 3):
        months = range(first, first+3)
        headings = [calendar.month_name[m] for m in months]
        lines.append(" "*6+"    ".join(h.rjust((20+len(h))//2).ljust(20) for h in headings))
        lines.append(" "*6+"    ".join(["Su Mo Tu We Th Fr Sa"]*3))
        weeks = [cal.monthdayscalendar(1969, m) for m in months]
        for row in itertools.zip_longest(*weeks, fillvalue=[0]*7):
            cells = [" ".join(f"{d:2}" if d else "  " for d in week) for week in row]
            if not row[-1][-1]:
                cells[-1] = cells[-1].rstrip() + (" " if any(row[-1]) else "")
            lines.append(" "*6+"    ".join(cells))
        lines.append("")
    return "\n".join(lines)+"\n"


def array_growth():
    def growth(n):
        for i in range(1, n+1):
            if i in (1, 21):
                yield f"EXPAND TO CAPACITY {i+19}"
                yield f"NEW ITEMARRAY WITH {i+19} ELEMENTS"
            yield f"SIZE IS {i}"
    words = ("WE HAVE SEEN THAT ARRAYS ARE A VERY CONVENIENT WAY OF STORING SIMPLE "
             "VALUES AND REFERENCES TO MORE COMPLEX CLASS OBJECTS IN AN ORDERED LIST .")
    lines = list(growth(26))
    lines.extend(f"{i}: {w}" for i, w in enumerate(words.split(), 1))
    lines.extend(growth(10))
    for step in (1, 2):
        lines.extend(f"{i:4}: {x*x:10.2f}" for i, x in enumerate(range(1, 11, step), 1))
    return "\n".join(lines)+"\n"


inputs = {
    "determinant-and-permanent": "2\n1 2\n3 4\n",
    "dining-philosophers": "1\n",
    "string-length-1": "  A B   \n\nJanuary\r\nlast",
    "string-length-2": "!!!  \n +-=\n",
    "rain": " ".join(str(i%7) for i in range(1,32)),
    "brownian-tree": "1\n",
    "a+b": "  5 -10\n\n+42 8\n0 0",
    "balanced-brackets": "1\n",
    "chaos-game": "1\n",
    "create-a-two-dimensional-array-at-runtime": "4 7\n",
}

expected = {
    "ordered-words": "abcdef\naabbcc\n",
    "abc-problem": "".join(f"{word} => {answer} OK\n" for word, answer in zip(
        ("A", "BARK", "BOOK", "TREAT", "COMMON", "SQUAD", "CONFUSE"), "TTFTFTT")),
    "determinant-and-permanent": (
        f"DETERMINANT ... : {1*4-2*3:20.9E}\nPERMANENT ..... : {1*4+2*3:20.9E}\n"),
    "arrays-2": array_growth(),
    "calendar": year_grid(),
    "village": village(),
    "dining-philosophers": philosophers(),
    "sieve-of-eratosthenes-2": coroutine_sieve(),
    "sorting-algorithms-sleep-sort": "  1  2  3  3  4  6  7  9\n",
    "jensens-device": f"{sum(1/i for i in range(1,101)):14.6E}",
    "nested-function": "    1. FIRST\n    2. SECOND\n    3. THIRD\n",
    "power-set": "".join(json.dumps([[i+1 for i in range(n) if mask & (1<<(n-i-1))]
                                    for mask in range(1<<n)], separators=(',',':'))+"\n\n"
                         for n in range(5)),
    "accumulator-factory": "         1\n         6\n    8.3000\n",
    "sort-an-array-of-composite-structures": "ADAM 2341\nBERNIE 122\nDAVID 19\nJOE 5531\nWALTER 1234\n\n",
    "tokenize-a-string-with-escaping": (
        "INPUT: 'ONE^|UNO||THREE^^^^|FOUR^^^|^CUATRO|'\n"
        "PART1: 'ONE|UNO'\nPART2: ''\nPART3: 'THREE^^'\nPART4: 'FOUR^|CUATRO'\nPART5: ''\n"),
    "vector-products": (
        "A           = (3.000000, 4.000000, 5.000000)\n"
        "B           = (4.000000, 3.000000, 5.000000)\n"
        "C           = (-5.000000, -12.000000, -13.000000)\n"
        "A . B       = 49.000000\nA X B       = (5.000000, 5.000000, -7.000000)\n"
        "A . (B X C) = 6.000000\nA X (B X C) = (-267.000000, 204.000000, -3.000000)\n"),
    "string-length-1": '"  A B" BYTE LENGTH = 5\n"January" BYTE LENGTH = 7\n"last" BYTE LENGTH = 4\n',
    "string-length-2": '"!!!" CHARACTER LENGTH = 3\n" +-=" CHARACTER LENGTH = 4\n',
    "4-rings-or-4-squares-puzzle": rings(),
    "array-length-1": "2\n",
    "brownian-tree": brownian_tree(),
    "classes": "    5 +     2 =     7\n",
    "dogs": "Woof!\n",
    "inheritance-single": "",
    "kronecker-product": kronecker([[1,2],[3,4]], [[0,5],[6,7]], 2) + "\n"
                         + kronecker([[0,1,0],[1,1,1],[0,1,0]], [[1,1,1,1],[1,0,0,1],[1,1,1,1]], 1),
    "sorting-algorithms-bubble-sort": "".join(f"{x:5}" for x in sorted([6,8,5,9,3,2,2,1,4,7])) + "\n",
    "a+b": "-5\n50\n0\n",
    "balanced-brackets": brackets(),
    "chaos-game": chaos(),
    "create-a-two-dimensional-array-at-runtime": "99\n",
    "loops-break": until_ten(),
    "100-doors": "All doors closed but " + ", ".join(str(i*i) for i in range(1, 11)) + "\n",
    "99-bottles-of-beer-1": first_bottles(),
    "ackermann-function": "".join(f"Ackermann({4-i},{3*i:2}) = {a}\n"
                                  for i, a in enumerate([13, 61, 15, 11, 13])),
    "arrays-1": "STATIC AT 4: 10\nDYNAMIC AT 4: 10\n",
    "babbage-problem": "THE SMALLEST NUMBER: 25264\nTHE SQUARE : 638269696\n",
    "binary-digits": "".join(f"{n:b}\n" for n in (5, 50, 9000)),
    "case-sensitivity-of-identifiers": "There is just one dog, named Bernie  \n",
    "conditional-structures-2": "::BBCC\n",
    "copy-a-string": "THIS IS CONSTANT TEXT\nT\nT\nXHIS IS CONSTANT TEXT\n",
    "count-occurrences-of-a-substring": "3\n2\n",
    "day-of-the-week": "".join(f"{y}\n" for y in range(2008, 2122) if calendar.weekday(y, 12, 25) == 6),
    "factorial": "factorials:\n" + "".join(f"{n:2}{math.factorial(n):8}\n" for n in (0, 1, 2, 6, 9)),
    "five-weekends": weekends(),
    "fizzbuzz": "".join((("Fizz" if i % 3 == 0 else "") + ("Buzz" if i % 5 == 0 else "")
                         or f"{i:3}") + "\n" for i in range(1, 101)),
    "function-definition": "56\n",
    "greatest-common-divisor": "".join(
        "".join(f"  ({a},{b:2}){math.gcd(a,b):3}" for a in range(0, 22, 2)) + "\n"
        for b in range(1, 38, 5)),
    "levenshtein-distance": "3\n8\n",
    "loops-continue": "".join(f"{n:5}" + (", " if n % 5 else "\n") for n in range(1, 11)),
    "palindrome-detection": "".join(
        ("IS   " if s == s[::-1] else "ISN'T") + f' PALINDROME: "{s}"\n'
        for s in ("", "A", "AA", "ABA", "SALALAS", "MADAMIMADAM", "AB", "AAB", "ABCBDA")),
    "reverse-a-string": "asdf\nfdsa\n",
    "short-circuit-evaluation": logic_trace(),
    "sieve-of-eratosthenes-1": "".join(f"{n:5}\n" for n in range(2, 1000)
                                      if all(n % d for d in range(2, math.isqrt(n)+1))),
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


def searches():
    from bisect import bisect_left
    values = [1, 6, 17, 29, 45, 78, 79, 87, 95, 100]
    out = "ARRAY = (" + ", ".join(map(str, values)) + ")\n\n"
    for n in [0, 1, 7, 17, 95, 99, 100, 101]:
        i = bisect_left(values, n)
        k = i if n in values else -1-i
        for mode in ("RECURSIV", "ITERATIV"):
            out += f"LOOKUP {mode} {n:3} ... INDEX = {k:3}" + (" NOT FOUND!" if k < 0 else "") + "\n"
        out += "\n"
    return out


def zeckendorf():
    out = ""
    for n in range(21):
        rest = n
        bits = ""
        for f in (13, 8, 5, 3, 2, 1):
            bits += "1" if rest >= f else "0"
            if rest >= f:
                rest -= f
        out += f"{n:<2} {bits.lstrip('0') or '0':>6}\n"
    return out


def multiples(e):
    def series(step):
        n = (10**e - 1) // step
        return step*n*(n+1)//2
    return series(3) + series(5) - series(15)


roman = {1990: "MCMXC", 2008: "MMVIII", 1666: "MDCLXVI"}
def mandelbrot_image():
    """Independent iterative reference for the recursive card program."""
    width, height, limit = 32, 24, 100
    step = 4 / width
    image = ["P2", str(width), str(height), "255"]
    for row in range(height):
        for col in range(width):
            c = complex(-0.5 + (col + 0.5 - width / 2) * step,
                        (height / 2 - row - 0.5) * step)
            z = 0j
            for _ in range(limit):
                z = z*z + c
                if abs(z) >= 2:
                    image.append("0")
                    break
            else:
                image.append("255")
    return "\n".join(image) + "\n"


adapted = {
    "mandelbrot-set": "OUTPUT WILL BE WRITTEN TO out.pgm\n",
    "rot-13": "Fvzhyn 67: NOP klm!\n",
    "count-in-octal": "".join(f"{i} => {i:o}\n" for i in range(65)),
    "program-termination": "",
    "rain": "RAINFALL FOR JANUARY\n" + "".join(
        f"{i:4}:  " + "*"*(i%7) + "\n" for i in range(1,32)) + "\n",
    "string-concatenation": 'stringVariable: "head ", another: head and tail\n',
    "binary-search": searches(),
    "comments-1": "",
    "comments-2": "",
    "comments-3": "",
    "dogs": "Yap yap yap yap yap yap\n",
    "exponentiation-order": "5** 3 **2: 15625\n(5**3)**2: 15625\n5**(3**2): 1953125\n",
    "fibonacci-sequence": "  1  1  2  3  5  8 13 21 34 55\n",
    "perfect-numbers": "   6  28 496\n",
    "roman-numerals-decode": "".join(f'ROMAN "{t}" => {n}\n' for n,t in roman.items()),
    "roman-numerals-encode": "".join(f"YEAR {n} => {t}\n" for n,t in roman.items()),
    "sorting-algorithms-quicksort": " 1 2 2 3 7 8\n",
    "string-case": "upper: ALPHABETA, lower: alphabeta, soup: alphaBETA\n",
    "sum-multiples-of-3-and-5": "sum of positive multiples of 3 and 5: 233168\n"
                                + "".join(f"{multiples(e)}\n" for e in [0,1,3,5,10,20,40]),
    "zeckendorf-number-representation": zeckendorf(),
}


for direction in ("encode", "decode"):
    key = "roman-numerals-" + direction
    expected[key] = adapted[key]


def check(source, work, checks):
    if checks is adapted:
        lines = source.read_bytes().splitlines()
        if any(len(line) > 72 for line in lines):
            raise ValueError(f"{source.name}: source beyond column 72")
        # Present exactly 72 data columns, without the sequence field.
        cards = work / source.name
        cards.write_bytes(b"".join(line.ljust(72) + b"\n" for line in lines))
        source = cards
    result = subprocess.run(["rxvm", ROOT / "build/simula.rxbin", "-a", source],
                            capture_output=True, cwd=work, timeout=10)
    if result.returncode:
        message = result.stdout.decode(errors="replace").strip()
        if result.returncode != 1 or not message.startswith("Line "):
            raise RuntimeError(f"{source.name}: compiler failure {result!r}")
        return "rejected", " ".join(message.split())
    (work / "program.rxas").write_bytes(result.stdout)
    subprocess.run(["rxas", "program"], cwd=work, timeout=10, check=True)
    if source.stem == "count-in-octal" and checks is expected:
        return "assembled", "Prints through MAXINT; see bounded card test"
    if source.stem == "average-loop-length" and checks is expected:
        return "assembled", "20 million trials exceed the normal test budget"
    if source.stem not in checks:
        return "assembled", "Needs an output check"
    if source.stem == "ordered-words":
        (work / "unixdict.txt").write_bytes(b"abcdef\naabbcc\nabc\ndefba\n")
    actual = subprocess.run(["rxvm", "program.rxbin"], cwd=work, timeout=10,
                            check=True, input=inputs.get(source.stem, ""),
                            stdout=subprocess.PIPE, text=True).stdout
    if actual != checks[source.stem]:
        raise RuntimeError(f"{source.name}: unexpected output {actual[:150]!r}")
    if source.stem == "mandelbrot-set":
        if (work / "out.pgm").read_text() != mandelbrot_image():
            raise RuntimeError("Mandelbrot PGM differs from the iterative reference")
    if source.stem == "string-length-2":
        return "limited", "Punctuation only. UTF-8 algorithm incompatible with EBCDIC RANK"
    return "passed", "-"


report = ROOT / "build/compatibility.tsv"
sources = sorted((HERE / "sources").glob("*.simula"))
missing = expected.keys() - {p.stem for p in sources}
if missing:
    sys.exit(f"Missing test cases: {missing}")
baseline = (HERE / "baseline.tsv").read_text().splitlines()[1:]
if {row.split("\t")[0] for row in baseline} != {p.name for p in sources}:
    sys.exit("Original corpus differs from the baseline file list")
counts = {"passed": 0, "limited": 0, "assembled": 0, "rejected": 0}
with report.open("w", encoding="utf-8") as out:
    print("source", "status", "diagnostic", sep="\t", file=out)
    for source in sources:
        with tempfile.TemporaryDirectory() as work:
            status, diagnostic = check(source, Path(work), expected)
        counts[status] += 1
        print(source.name, status, diagnostic, sep="\t", file=out)
        if source.stem == "count-in-octal" and status != "assembled":
            sys.exit(f"{source.name}: {diagnostic}")
        if source.stem in expected and status not in ("passed", "limited"):
            print(source.name, diagnostic, file=sys.stderr)
print(len(sources), "sources:", counts, report)
if counts["passed"] + counts["limited"] != len(expected):
    sys.exit(1)

if {p.stem for p in (HERE / "adapted").glob("*.simula")} != adapted.keys():
    sys.exit("Adapted source files and output checks differ")
for name in adapted:
    with tempfile.TemporaryDirectory() as work:
        status, diagnostic = check(HERE / "adapted" / (name + ".simula"), Path(work), adapted)
        if status != "passed":
            sys.exit(f"{name}: {diagnostic}")
print(f"{len(adapted)} separately adapted card-source tests passed")
