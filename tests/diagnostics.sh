#!/bin/sh
set -eu
work=$(mktemp -d build/diagnostics.XXXXXXXX)
trap 'rm -rf "$work"' EXIT
run() {
    ./simc --run "$@" "$work/program.rxbin" >"$work/out" 2>"$work/err"
}
reject_numbered() {
    printf '%s\n' "$1" >"$work/reject.sim"
    rc=0
    run "$work/reject.sim" || rc=$?
    test "$rc" = 1
    grep -Fxq "$2" "$work/err"
}
reject_numbered 'begin integer i,i end' 'SIM508 E LINE 1: Duplicate declaration near [I]'
reject_numbered 'begin integer i
i:=1 end' 'SIM305 E LINE 2: Expected ; near [I]'
reject_numbered 'begin outtext("bad' 'SIM104 E LINE 1: Newline in literal near ["bad]'
reject_numbered "begin outchar('a" 'SIM105 E LINE 1: Newline in literal near ["a]'
reject_numbered 'begin xyz:=1 end' 'SIM525 E LINE 1: Unknown identifier or unsupported construct near [XYZ]'
rc=0
run "$work/missing.sim" || rc=$?
test "$rc" = 1
grep -Fxq "SIMA04 E Cannot read $work/missing.sim" "$work/err"
echo 'begin error("user message") end' >"$work/user.sim"
rc=0
run "$work/user.sim" || rc=$?
test "$rc" = 1
grep -Fxq 'ZYQ104 user message' "$work/out"

run --trace --symbdump --profile examples/factorial.sim
grep -qx '6! = 720' "$work/out"
grep -qx 'TRACE line 4 ASSIGN F = 720' "$work/err"
grep -qx '6 line 4 STATEMENT F' "$work/err"
grep -q '^MAIN .*F=720' "$work/err"
run --trace=-11 examples/factorial.sim
test "$(wc -l <"$work/err")" -eq 2
grep -qx 'TRACE line 4 ASSIGN F = 720' "$work/err"
run --symbdump tests/prefix.sim
grep -qx 'CHILD #1  Y=3  X=2  I=6' "$work/err"
run --trace=3 examples/factorial.sim
test ! -s "$work/err"

cat >"$work/error.sim" <<'SIM'
begin integer i; integer array a(1:2);
 i := 1; i := 2; i := 3;
 a(i) := 0
end
SIM
rc=0
run --trace=2 --symbdump --profile "$work/error.sim" || rc=$?
test "$rc" = 8
grep '^TRACE ' "$work/err" >"$work/history"
printf '%s\n' 'TRACE line 2 ASSIGN I = 2' 'TRACE line 2 ASSIGN I = 3' >"$work/expected"
diff -u "$work/expected" "$work/history"
grep -qx 'MAIN  I=3' "$work/err"
grep -q '^PROFILE ' "$work/err"

cat >"$work/control.sim" <<'SIM'
begin external assembly procedure trace, notrace, traceoff, traceon, tracetxt;
 external assembly integer procedure tracecnt;
 integer i;
 i := 1; i := 2; i := 3; trace(-2); trace(-2);
 tracetxt(0,"VALUE"); traceoff(0); trace(1); i := 4; traceon(0);
 i := 5; i := 6; trace; notrace; i := 7; outint(tracecnt,1); outimage
end
SIM
run --trace=3 "$work/control.sim"
grep -qx 7 "$work/out"
printf '%s\n' 'TRACE line 4 ASSIGN I = 2' 'TRACE line 4 ASSIGN I = 3' 'TRACE VALUE = 5' >"$work/expected"
diff -u "$work/expected" "$work/err"

cat >"$work/inspect.sim" <<'SIM'
begin
 external assembly procedure symbdump;
 class point(x); integer x; begin real y; end;
 ref(point) p;
 procedure add(n); value n; integer n;
 begin integer z;
 z := n+1; symbdump(4,"HERE")
 end;
 p :- new point(9); p.y := 1.5; add(3)
end
SIM
for mode in native decimal ibm370; do
    run --mode "$mode" "$work/inspect.sim"
    grep -qx HERE "$work/err"
    grep -qx 'ADD  N=3  Z=4' "$work/err"
    grep -qx 'POINT #1  X=9  Y=1.5' "$work/err"
done

cat >"$work/deck" <<'JCL'
//M JOB
//C EXEC SIMCG,GOPARM='TRACE=2',
//             PARM.GO='SYMBDUMP=4'
//SIM.SYSIN DD *
begin integer i; i := 3 end
/*
JCL
run --mode ibm370 "$work/deck"
grep -qx 'MAIN  I=3' "$work/err"
grep -qx '1 line 5 ASSIGN I' "$work/err"
run --trace --symbdump tests/nestedhold.sim
grep -qx 1234 "$work/out"
grep -qx 'TRACE SIMULATION CLOCK = 5' "$work/err"
grep -qx 'TRACE line 5 EXIT PAUSE = 4' "$work/err"
run --trace tests/name.sim
grep -qx 79224 "$work/out"
grep -q ' THUNK COMPLETE$' "$work/err"
./simc examples/hello.sim "$work/plain.rxas"
if grep -q 'db_event' "$work/plain.rxas"; then exit 1; fi
if run --trace=bad examples/hello.sim; then exit 1; fi
echo 'PASS trace, symbolic dumps and profile'
