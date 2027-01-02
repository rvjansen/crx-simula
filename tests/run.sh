#!/bin/sh
set -eu
./simc --run tests/arguments.sim build/arguments.rxbin -- "two words" "" -x >build/arguments.actual
printf '%s\n' 3 '[two words]' '[]' '[-x]' >build/arguments.expected
diff -u build/arguments.expected build/arguments.actual
rxlean build/arguments.rxbin >build/arguments.actual
printf '0\n' >build/arguments.expected
diff -u build/arguments.expected build/arguments.actual
echo "PASS command-line arguments"

# IBM-1047 brackets, caret and NOT differ from CP037. Test NL and LF.
printf '\202\205\207\211\225\100\154\025\226\244\243\243\205\247\243\115\177\255\275\137\260\121\177\135\136\100\154\045\226\244\243\211\224\201\207\205\100\205\225\204' >build/1047.sim
./simc --source-encoding cp1047 --run build/1047.sim build/1047.rxbin >build/1047.actual
printf '[]^¬é\n' >build/1047.expected
diff -u build/1047.expected build/1047.actual
echo "PASS CP1047 source"

check() {
    stem=build/$(basename "$1" .sim)
    if [ "$#" -eq 3 ]; then
        ./simc --charset "$3" "$1" "$stem.rxas"
    else
        ./simc "$1" "$stem.rxas"
    fi
    rxas "$stem.rxas"
    rxvm "$stem.rxbin" >"$stem.actual"
    printf '%s\n' "$2" >"$stem.expected"
    diff -u "$stem.expected" "$stem.actual"
    echo "PASS $1"
}
sh tests/check-charset
sh tests/diagnostics.sh
sh tests/ibm/instream.sh
./simc --module examples/stringtreemap.sim build/treemap.smi
./simc --lib build --rxbin tests/crexxmap.sim build/crexxmap.rxbin
rxvm build/crexxmap.rxbin >build/crexxmap.actual
grep -Fx 'maps agree' build/crexxmap.actual
echo 'PASS Simula and cREXX StringTreeMap'
sh tests/crexxapp.sh
sh tests/crexxexport.sh
check tests/crexxplugins.sim 'plugins OK'
grep -Fq '".autoload" "classlib_native"' build/crexxplugins.rxas
grep -Fq '".autoload" "classlib"' build/crexxplugins.rxas
check tests/crexxclasses.sim 'last 1 0ab'
check tests/crexxvalues.sim '0001-01-02 0aZbc ok'
# Use a private classlib so the SDK installation stays untouched.
(
    work=$(mktemp -d build/numeric.XXXXXXXX)
    trap 'rm -rf "$work"' EXIT
    root=$PWD
    cd "$work"
    rxc -o classlib "$root/tests/crexxnumeric"
    rxas classlib
    for mode in native decimal ibm370; do
        "$root/simc" --run --mode "$mode" "$root/tests/crexxnumeric.sim" probe.rxbin > actual
        expected='values nested integer unchanged long'
        if [ "$mode" = decimal ]; then expected="$expected precise"; fi
        printf '%s\n' "$expected" > expected
        diff -u expected actual
        echo "PASS cREXX numeric arguments and results in $mode mode"
    done
    echo 'begin external crexx class math.NumericProbe as Probe; ref(Probe) p; p :- new Probe("bad") end' > bad.sim
    if "$root/simc" bad.sim 2>error.log; then exit 1; fi
    grep -F 'Expected numeric cREXX argument' error.log
)
check examples/hello.sim 'Hello, World'
check examples/factorial.sim '6! = 720'
check examples/recursive.sim '5040/7'
(
    work=$(mktemp -d build/driver.XXXXXXXX)
    trap 'rm -rf "$work"' EXIT
    src="$work/input file.sim"
    cp examples/recursive.sim "$src"
    ./simc >"$work/brief"
    grep -q 'Use --help' "$work/brief"
    ./simc --help >"$work/help"
    ./simc -help >"$work/short-help"
    cmp "$work/help" "$work/short-help"
    grep -q 'rxas, default' "$work/help"
    ./simc -run -mode decimal --digits 34 -cards -lib "$work" -- "$src" "$work/alias.rxbin" >"$work/result"
    cmp build/recursive.expected "$work/result"
    CC=missing-compiler ./simc --rxbin "$src"
    rxvm "$work/input file.rxbin" >"$work/result"
    cmp build/recursive.expected "$work/result"
    ./simc --run "$src" "$work/run result.rxbin" >"$work/result"
    cmp build/recursive.expected "$work/result"
    test -s "$work/run result.rxbin"
    status=0
    ./simc --run tests/conformance/negative-blanks.sim "$work/trap.rxbin" 2>"$work/error" || status=$?
    test "$status" = 8
    ./simc --rxas "$src" "$work/saved.rxas"
    cp "$work/saved.rxas" "$work/previous"
    if ./simc --native --rxbin "$src" "$work/saved.rxas" 2>"$work/error"; then exit 1; fi
    if CC=missing-compiler ./simc --native "$src" "$work/saved.rxas" 2>"$work/error"; then exit 1; fi
    cmp "$work/previous" "$work/saved.rxas"
    echo 'PASS driver output options and failed build preservation'
)
check examples/points.sim '8 5'
check tests/mainframe.sim '240 1930
 2 -1 -2  1
 1 2 4 6 9
10' ebcdic
check tests/parameters.sim '-13957'
check tests/callback.sim '8'
check tests/boundmethod.sim ' 715'
check tests/refcallback.sim '7'
check tests/value-real.sim ' 3.5 2.0'
check tests/jumps.sim 'ok'
check tests/ibm/probes/typed.sim '2'
check tests/ibm/probes/literal-rank.sim '129194131' ebcdic
check tests/methodjump.sim '4'
check tests/nonlocal.sim '123'
check tests/switchscope.sim 'ok'
check tests/unused-switch.sim 'ok'
check tests/ibm/designators/lazy.sim 'AIB'
check tests/ibm/designators/recursive.sim 'AB'
check tests/ibm/control/calljump.sim '7'
check tests/escape.sim ' 5 8'
check tests/stackescape.sim ' 2 5 2 5'
# A suspended caller and a returned activation cannot receive a jump.
for name in jumpresume expired; do
    ./simc "tests/$name.sim" "build/$name.rxas"
    rxas "build/$name.rxas"
    rc=0
    rxvm "build/$name.rxbin" >"build/$name.actual" || rc=$?
    test "$rc" = 1
    printf '%s\n' 'ZYQ007 Inactive label activation' | diff -u - "build/$name.actual"
    echo "PASS tests/$name.sim"
done
# The solver assumes ASCII SPACE. Keep the original unchanged and exercise
# all permutations, recursive method calls and divide-by-zero label exits.
sed "s/SPACE := CHAR(32)/SPACE := ' '/" tests/compat/sources/24-game-solve.simula >build/solve-ebcdic.sim
./simc --charset ebcdic build/solve-ebcdic.sim build/solve-ebcdic.rxas
rxas build/solve-ebcdic
echo '6 6 6 6' | rxvm build/solve-ebcdic.rxbin >build/solve-ebcdic.actual
test "$(tail -1 build/solve-ebcdic.actual)" = '168 SOLUTIONS FOUND'
test "$(grep -c '=    24.0000$' build/solve-ebcdic.actual)" = 168
test "$(wc -l <build/solve-ebcdic.actual | tr -d ' ')" = 170
echo 'PASS 24-game solver with EBCDIC space'
sed "s/SPACE := CHAR(32)/SPACE := ' '/" tests/compat/sources/runtime-evaluation-in-an-environment.simula >build/env-ebcdic.sim
check build/env-ebcdic.sim '    24.000' ebcdic
check tests/qualification.sim '1123311 ok'
check tests/arrayfield.sim '77'
# End the original comment before the second array copy loop.
sed 's/reduce one index expression to a variable$/reduce one index expression to a variable;/' tests/compat/sources/array-concatenation.simula >build/concat-fixed.sim
check build/concat-fixed.sim '   3.00  10.00  17.00   0.00   5.00  10.00  15.00
   1.00   3.00   5.00
   1.00   3.00   5.00  -1.00  -4.00  -7.00 -10.00'
check tests/textframes.sim 'aBcDefBcDecDbcde
5213=#0
aBZDefBZDe
aaBZDfaBZD
aaXZDf'
check tests/textfields.sim 'xy    xy 2
xqqq  xqq'
check tests/textedit.sim '[   123   ]
 hello   ABCD
éüöà'
check tests/localclass.sim ' 11 22 33'
check tests/localvirtual.sim '14'
check tests/localresume.sim ' 4 6'
check tests/nestedclass.sim ' 17 24'
check tests/identity.sim '12345'
check examples/array.sim ' 4 1 0 1 4'
check tests/control.sim 'Hi "there"
  3  2  1
!!!'
printf '%-72s00000001\n' 'BEGIN INTEGER ABCDEFGHIJKLM; ABCDEFGHIJKLZ:=9$' >build/cards.sim
printf '%-72s00000002\n' 'OUTINT(abcdefghijkl,1); OUTIMAGE END;' >>build/cards.sim
./simc --cards build/cards.sim
rxas build/cards
test "$(rxvm build/cards)" = 9
echo 'PASS card input and identifier truncation'
reject() {
    printf '%s\n' "$1" >build/bad.sim
    echo sentinel >build/bad.rxas
    if ./simc build/bad.sim 2>build/error.log; then exit 1; fi
    grep -F "$2" build/error.log
    test "$(cat build/bad.rxas)" = sentinel
}
reject 'begin external crexx class other.StringTreeMap as Map; end' 'Unknown cREXX class other.stringtreemap'
reject 'begin external crexx class data.StringTreeMap; class StringTreeMap;; end' 'Duplicate declaration'
reject 'begin external crexx class data.StringTreeMap as Map; ref(Map) m; m.put(1,"x") end' 'Type mismatch'
reject 'begin external crexx class data.StringTreeMap as Map; ref(Map) m; m.clear end' 'Unknown cREXX method data.stringtreemap.clear'
reject 'begin external crexx class data.StringArrayList as L; ref(L) x; outint(x.clear,1) end' 'Procedure has no result'
reject 'begin external crexx class data.StringTreeMap as Map; ref(Map) m; m.keyArray end' 'Unsupported cREXX type'
reject 'begin external crexx class data.StringStack as S; ref(S) x; x.push end' 'Missing cREXX argument'
reject 'begin external crexx class data.StringTreeMap as Map; ref(Map) m; m.iterator end' 'missing cREXX import for data.stringtreemapiterator'
reject 'begin procedure p(f); procedure f is procedure f(x); integer x;; begin end; procedure q; begin end; p(q) end' 'Procedure signature mismatch'
reject 'begin procedure p(f); integer procedure f; begin end; procedure q; begin end; p(q) end' 'Procedure result mismatch'
reject 'begin procedure p(a); value a; text array a; begin end end' 'Invalid VALUE array type'
reject 'begin procedure p(l); label l; goto l; p(missing) end' 'Undefined label'
reject 'begin class a;; class b;; ref(a) x; x :- if true then new a else new b end' 'Incompatible reference alternatives'
reject 'begin class a;; ref(a) x; x :- this a end' 'THIS outside class'
reject 'begin class a; virtual: integer procedure f; begin end; a class b; begin real procedure f; f:=2; end; end' 'Virtual result type mismatch'
reject 'begin procedure p; begin class hidden;; end; ref(hidden) x; end' 'Unknown reference class'
reject 'begin class a; begin class hidden;; end; ref(hidden) x; end' 'Unknown reference class'
reject 'begin if 1 =/= 2 then outimage end' 'Expected object references'
reject 'begin if none = none then outimage end' 'Use == or =/='
reject 'begin integer x=4; x:=5 end' 'Cannot assign to constant'
reject 'begin goto missing end' 'Undefined label'
reject 'begin integer x,X; end' 'Duplicate declaration'
reject 'begin external assembly procedure readinto; integer n=1; readinto(n) end' 'Invalid free-format argument'
reject 'begin external assembly procedure writeout; writeout(1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19) end' 'At most 18 free-format arguments'
reject 'begin outint(missing,1) end' 'Unknown identifier'
reject 'begin integer n; n:=true end' 'Type mismatch'
reject 'begin outtext("broken)' 'Newline in literal'
reject 'begin integer n; n:=2+' 'Expected expression'
echo 'PASS diagnostics and output preservation'
echo 'BEGIN INTEGER ARRAY A(0:2); OUTINT(A(3),1) END' >build/bounds.sim
./simc build/bounds.sim
rxas build/bounds
if rxvm build/bounds >build/bounds.log 2>&1; then exit 1; fi
grep -q OUT_OF_RANGE build/bounds.log
echo 'PASS runtime bounds check'
echo 'BEGIN REF(INFILE) F; F :- NEW INFILE("build/missing-directory/input.txt"); F.OPEN(BLANKS(132)) END' >build/missing-open.sim
./simc build/missing-open.sim
rxas build/missing-open
if rxvm build/missing-open >build/missing-open.log 2>&1; then exit 1; fi
grep -Fq 'Cannot open file: build/missing-directory/input.txt' build/missing-open.log
echo 'PASS missing input file diagnostic'
check tests/name.sim '79224'
check tests/sets.sim '310'
check tests/events.sim '2121!'
check tests/prefix.sim 'AB6 3'
check tests/order.sim 'Y4123'
check tests/nested.sim '780123801237'
check tests/nestedhold.sim '1234'
check tests/recname.sim '11 50'
check tests/continuation.sim '67'
check tests/preempt.sim '1MAR32M'
./simc --cards tests/library.sim build/library.rxas
rxas build/library
echo 'first second' | SIMULA_PARM='A,B=5,C==3,D,,E' rxvm build/library >build/library.actual
printf '%s\n' 'Ab12 7 9' 'AB5C=3D,E' 'TIME 32767' 'firstsecond' >build/library.expected
diff -u build/library.expected build/library.actual
echo 'PASS OSSIMULA copy card and library procedures'

./simc tests/assembly.sim build/assembly.rxas
rxas build/assembly
status=0
rxvm build/assembly >build/assembly.actual || status=$?
test "$status" = 17
printf '%s\n' '5 1.5 2147483647Id42' >build/assembly.expected
diff -u build/assembly.expected build/assembly.actual
echo 'PASS explicit assembly declarations and SETCC'

forced_error() {
    echo "begin external assembly procedure error; $1 end" >build/forced.sim
    ./simc build/forced.sim
    rxas build/forced
    status=0
    rxvm build/forced >build/forced.actual || status=$?
    test "$status" = 8
    printf 'ZYQ104 %-16.16s\n' "$2" >build/forced.expected
    diff -u build/forced.expected build/forced.actual
}
forced_error 'error' 'FORCED ERROR'
forced_error 'error("1234567890123456789")' '1234567890123456789'
echo 'PASS assembly ERROR diagnostics and return code'
check tests/bookfeatures.sim ' -27'
check tests/lamprecht.sim 'TTTFFFTT
 1.00 0.75 0.50 0.25 0.00
-23  75.0,
OK  5.03'
sh tests/modules/run.sh
reject 'begin external assembly procedure put; ref(outfile) g; put(g,42) end' 'Expected binary variable'
reject 'begin external assembly procedure get; ref(outfile) g; integer i; get(g,i) end' 'Wrong binary file direction'
reject 'begin external assembly procedure get; ref(infile) f; integer i=2; get(f,i) end' 'Unsupported binary variable'
