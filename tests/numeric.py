"""Compare the compiler's numeric operations with Python's math library."""
import math
import subprocess

subprocess.run(["./simc", "tests/numeric.sim", "build/numeric.rxas"], check=True)
subprocess.run(["rxas", "build/numeric.rxas"], check=True)
data = "-7 -2.5 -1 -.75 -0.01 0\n .125 .5 1 1.25&&0 &1 2&-4\n"
xs = [-7, -2.5, -1, -.75, -.01, 0, .125, .5, 1, 1.25, 10, .0002]
lines = subprocess.run(["rxvm", "build/numeric.rxbin"], check=True, input=data,
                       text=True, stdout=subprocess.PIPE, timeout=10).stdout.splitlines()
if len(lines) != len(xs):
    raise AssertionError(lines)
for x, line in zip(xs, lines):
    expected = [abs(x), (x > 0) - (x < 0), math.floor(x),
                math.sin(x), math.cos(x), math.tan(x), math.atan(x),
                math.sinh(x), math.cosh(x), math.tanh(x), math.exp(x)]
    if x > 0:
        expected += [math.log(x), math.sqrt(x)]
    if abs(x) <= 1:
        expected += [math.asin(x), math.acos(x)]
    actual = list(map(float, line.split()))
    if len(actual) != len(expected) or any(
            not math.isclose(a, e, abs_tol=5.1e-8, rel_tol=0)
            for a, e in zip(actual, expected)):
        raise AssertionError((x, actual, expected))
print("PASS numeric input and math functions")
