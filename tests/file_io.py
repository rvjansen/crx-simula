"""End-to-end image, editing, printer and record tests in isolated directories."""
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]


def check(source, expected, *, mode="native", files=None, outputs=None,
          stdin="", status=0):
    with tempfile.TemporaryDirectory() as work:
        path = Path(work)
        for name, data in (files or {}).items():
            (path / name).write_bytes(data)
        (path / "program.sim").write_text(source)
        subprocess.run([ROOT / "simc", "--mode", mode, "program.sim"],
                       cwd=work, check=True, timeout=15)
        subprocess.run(["rxas", "program"], cwd=work, check=True, timeout=10)
        run = subprocess.run(["rxvm", "program"], input=stdin, text=True,
                             capture_output=True, cwd=work, timeout=10)
        assert run.returncode == status, (mode, run)
        assert run.stdout == expected, (mode, run.stdout, expected)
        for name, data in (outputs or {}).items():
            actual = (path / name).read_bytes()
            assert actual == data, (name, actual, data)


for mode in ("native", "decimal", "ibm370"):
    check("""begin text t;
      outtext("abcd"); sysout.setpos(2); outchar('X'); outimage;
      t:-blanks(8); t.sub(2,5).putfix(2.5,2); outtext(t); outimage;
      t.putfrac(-123,2); outtext(t); t.setpos(1); outint(t.getfrac,6); outimage;
      outfrac(-123456789,4,0); outimage;
      lowten('@'); outreal(12.5,3,0); outimage;
      inimage; sysin.setpos(2); outint(sysin.infrac,0); outchar(inchar);
      outfix(inreal,1,6); outimage; outtext("tail")
    end""", "aXcd\n  2.50  \n   -1.23  -123\n-12 345.678 9\n1.25@+01\n"
           "123456789! 100.0\ntail", stdin="x1,234.567 89! 1@2\n", mode=mode)
    check("""begin ref(infile) f; ref(outfile) g;
      f:-new infile("data"); g:-new outfile("result");
      if f.open(blanks(20)) then g.open(blanks(9));
      while not f.lastitem do begin
        g.outint(f.inint,3); g.outfix(f.inreal,2,6); g.outimage
      end;
      g.outtext("123456789xyz"); g.setpos(2); g.outchar('a');
      if f.close then g.close
    end""", "", files={"data": b"1 2.5\n\n -3 0.25"}, mode=mode,
          outputs={"result": b"  1  2.50\n -3  0.25\n123456789\nxaz\n"})

check("""begin text t; t:-blanks(2); t.putint(123); outtext(t); outimage end""",
      "**\nSIMULA edit overflow\n", status=4)
check("""begin outint(123,2); outimage end""",
      "**\nSIMULA edit overflow\n", mode="ibm370", status=4)
check("""begin ref(infile) f;
  f:-new infile("missing");
  if not f.open(blanks(20)) then outtext("missing"); outimage;
  f:-new infile("data");
  if f.open(blanks(20)) then begin
    f.inimage; outint(f.pos,1); f.setpos(2); outint(f.image.pos,1);
    if f.close then outtext("ok"); outimage
  end;
  sysout.image.sub(2,4).putint(42); outimage
end""", "missing\n12ok\n   42\n", files={"data": b"hello\n"})

check("""begin ref(printfile) p;
  procedure show(f); ref(printfile) f; begin f.outtext("hi"); f.outimage end;
  show(sysout);
  p:-new printfile("printer"); p.open(blanks(12)); p.linesperpage(5);
  p.spacing(2); show(p); outint(p.line,1); p.eject(2);
  outint(p.page,1); outint(p.line,1); outimage; p.close
end""", "hi\n322\n", outputs={"printer": b"hi\n\n\f\n"})

check("""begin ref(directfile) f; ref(directbytefile) b;
  f:-new directfile("records"); f.open(blanks(5));
  f.locate(2); f.outtext("abc"); f.outimage;
  f.locate(1); f.outtext("first"); f.outimage;
  outint(f.location,1); outint(f.lastloc,1); outimage;
  f.close; f.open(blanks(5)); f.inimage; outtext(f.image);
  f.inimage; outtext(f.image); outimage;
  f.inimage; if f.endfile then outtext(f.image); outimage;
  f.locate(1); f.deleteimage; f.close;
  b:-new directbytefile("octets"); b.open; b.locate(4); b.outbyte(255);
  b.locate(2); b.outbyte(1); b.close;
  b.open; outint(b.lastloc,1); b.locate(4); outint(b.inbyte,4); outimage; b.close
end""", "22\nfirstabc  \n/*   \n4 255\n",
      outputs={"records": b"     abc  ", "octets": bytes([0, 1, 0, 255])})

check("""begin ref(infile) f; ref(outfile) g; ref(printfile) p;
  g:-new outfile("fixed"); if not g.setaccess("ebcdic") then outtext("bad");
  g.open(blanks(5)); g.outtext("aZ9"); g.outimage; g.outtext("01234");
  g.outimage; g.close;
  f:-new infile("fixed"); f.setaccess("CP037"); f.open(blanks(5));
  while not f.endfile do begin f.inimage; outtext(f.image); outimage end; f.close;
  g:-new outfile("variable"); g.setaccess("RECFM=V"); g.open(blanks(5));
  g.outtext("ab"); g.outimage; g.outimage; g.close;
  f:-new infile("variable"); f.setaccess("VARIABLE"); f.open(blanks(5));
  while not f.endfile do begin f.inimage; outtext(f.image); outimage end; f.close;
  p:-new printfile("asa"); p.setaccess("asa"); p.open(blanks(8));
  p.spacing(2); p.outtext("a"); p.outimage; p.eject(1);
  p.outtext("b"); p.outimage; p.close
end""", "aZ9  \n01234\nab   \n     \n",
      outputs={"fixed": "aZ9  01234".encode("cp037"),
               "variable": bytes.fromhex("00060000 6162 00040000"),
               "asa": b"0a\n1b\n"})
check("""begin ref(infile) f;
  outtext(intext(0)); outtext(sysin.intext(3)); outchar(inchar); outimage;
  f:-new infile("chars"); f.open(blanks(5));
  outtext(f.intext(4)); outchar(f.inchar); outimage; f.close
end""", "abcd\n12345\n", stdin="ab\n\ncd", files={"chars": b"12\n345"})

check("""begin ref(directbytefile) b; integer i;
  b:-new directbytefile("bytes"); b.open;
  for i:=1 step 1 until 256 do
    if b.inbyte <> i-1 then outtext("bad");
  b.locate(256); b.outbyte(255); b.close
end""", "", files={"bytes": bytes(range(256))},
      outputs={"bytes": bytes(range(256))})

# The descriptor must include its four bytes, and its payload must be complete.
for record in (bytes.fromhex("00030000"), bytes.fromhex("00080000 6162")):
    check("""begin ref(infile) f; f:-new infile("badrecord");
      f.setaccess("VARIABLE"); f.open(blanks(4)); f.inimage; f.close
    end""", "", files={"badrecord": record}, status=8)

print("PASS image, numeric, sequential, printer, direct and IBM record I/O")
