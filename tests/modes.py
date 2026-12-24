"""Compile, assemble and run arithmetic probes with each SIMULA backend."""
from decimal import Decimal, localcontext
from fractions import Fraction
from pathlib import Path
import subprocess
import tempfile

from precision import hfp


def run(source, *options, data=""):
    with tempfile.TemporaryDirectory() as work:
        path = Path(work) / "probe.sim"
        path.write_text(source)
        subprocess.run(["./simc", *options, path], check=True)
        subprocess.run(["rxas", "probe"], cwd=work, check=True)
        return subprocess.run(["rxvm", "probe"], cwd=work, input=data,
                              capture_output=True, text=True, check=True,
                              timeout=20).stdout.splitlines()


loop = """begin
 real x; long real y; integer i,j;
 for x := -3 step 0.2 until 2.4 do i:=i+1;
 for y := -3 step 0.2&&0 until 2.4&&0 do j:=j+1;
 outint(i,3); outint(j,3); outimage
end"""
for mode, count in [('native', 27), ('decimal', 28), ('ibm370', 27)]:
    assert run(loop, '--mode', mode)[0].split() == [str(count)] * 2, mode

for digits, typ, suffix in [(6, 'real', ''), (14, 'long real', '&&0')]:
    program = f"""begin
 {typ} x; integer i;
 x:=-3;
 for i:=1 step 1 until 28 do begin
   x:=x+0.2{suffix}; outfix(x,64,0); outimage
 end;
 x:=9007199254740992.0{suffix}; outfix((x+1)-x,2,0); outimage;
 x:=1048576; outfix((x+0.25)-x,2,0); outimage
end"""
    actual = list(map(Fraction, run(program, '--mode', 'ibm370')))
    expected = hfp(digits)
    assert actual == expected, (typ, [(x, y) for x, y in zip(actual, expected) if x != y])

stored = """begin
 real array a(1:2);
 real procedure divide(x); value x; real x; divide:=x/7;
 a(1):=divide(inreal); outfix(a(1)+a(2),80,0); outimage
end"""
for digits in (7, 34, 80):
    options = [] if digits == 34 else ['--digits', str(digits)]
    result = run(stored, '--mode', 'decimal', *options, data='1\n')
    with localcontext() as ctx:
        ctx.prec = digits
        assert result == [format(Decimal(1)/7, '.80f')], (digits, result)

tiny = """begin real x; x:=inreal;
 outfix(0+x,12,0); outimage; outfix(0-0.0,2,0); outimage end"""
assert run(tiny, '--mode', 'ibm370', data='0.00000095367431640625\n') == [
    '0.000000953674', '0.00']
fields = """begin
 class box(a); long real a; begin real b; end;
 ref(box) p;
 long real y;
 p:-new box(1.0&&0/7);
 y:=if true then p.a else 0.0;
 outfix(y,18,0); outimage;
 outfix(p.b,2,0); outimage;
 p.b:=p.a;
 outfix(p.b,18,0); outimage
end"""
assert run(fields, '--mode', 'ibm370') == [
    '0.142857142857142849', '0.00', '0.142857134342193604']
assert run(fields, '--mode', 'decimal') == [
    '0.142857142857142857', '0.00', '0.142857142857142857']

with tempfile.TemporaryDirectory() as work:
    output = Path(work) / 'saved.rxas'
    output.write_text('original')
    for args in [['--mode', 'unknown'], ['--digits', '7'],
                 ['--mode', 'decimal', '--digits', '0'],
                 ['--mode', 'decimal', '--digits', '1001'],
                 ['--mode', 'ibm370', '--digits', '34']]:
        proc = subprocess.run(['./simc', *args, 'examples/hello.sim', output],
                              capture_output=True)
        assert proc.returncode != 0 and output.read_text() == 'original', args
print('PASS arithmetic modes')
