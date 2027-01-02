.PHONY: all test conformance differential jesimport ibmprobes
EXE :=
FORGE_CC := $(CC)
ifeq ($(OS),Windows_NT)
EXE := .exe
FORGE_CC := cl
endif
SIMC := simc$(EXE)
SDK_BIN ?= $(shell dirname "$$(command -v rxc)")

all: $(SIMC)

$(SIMC): build/compiler/simc.rxbin build/compiler/simula.rxbin
	rxforge --cc "$(FORGE_CC)" --no-stdlib -p rxfs -O1 -s -o $@ $^ "$(SDK_BIN)/library.rxbin"

.PHONY: FORCE
FORCE:

build/compiler/simc.crexx: simc.crexx FORCE
	mkdir -p build/compiler
	@bash .github/scripts/stamp-simc.sh > $@.tmp
	@if cmp -s $@.tmp $@; then $(RM) $@.tmp; else mv $@.tmp $@; fi

build/compiler/simc.rxbin: build/compiler/simc.crexx build/compiler/simula.rxbin
	rxc -i build/compiler -o build/compiler/simc.rxas build/compiler/simc.crexx
	rxas-boot build/compiler/simc

# Keep downloaded SDKs, packaged toolchains and unrelated work in build/.
TEST_STEMS := 1047 bad bounds missing-open cards concat-fixed env-ebcdic forced solve-ebcdic
BUILD_STEMS := simc simula check $(TEST_STEMS) $(basename $(notdir $(wildcard examples/*.sim tests/*.sim)))

.PHONY: clean
clean:
	@$(RM) build/treemap.smi
	@$(RM) build/hashkeys/listval.smi build/hashkeys/hashkey.sim build/hashkeys/hashkey.smi
	@rmdir build/hashkeys 2>/dev/null || true
	@$(RM) simc simc.exe build/compiler/simc.crexx build/compiler/simc.crexx.tmp build/compiler/simc.rxas build/compiler/simc.rxbin build/compiler/simula.rxas build/compiler/simula.rxbin
	@rmdir build/compiler 2>/dev/null || true
	@$(RM) $(foreach ext,rxas rxbin actual expected,$(addsuffix .$(ext),$(addprefix build/,$(BUILD_STEMS))))
	@$(RM) $(addprefix build/,$(addsuffix .sim,$(TEST_STEMS))) build/bounds.log build/missing-open.log build/error.log
	@$(RM) build/compatibility.tsv build/cim-compatibility.tsv build/ibm.txt build/jes2.txt build/petstore-jes.txt build/petrush-jes.txt
	@rmdir build 2>/dev/null || true

.PHONY: verify
verify: test differential compat cim-corpus cim-compat seven ibmprobes
	diff -u tests/compat/current.tsv build/compatibility.tsv
	diff -u tests/compat/cim.tsv build/cim-compatibility.tsv

build/compiler/simula.rxbin: simula.crexx Makefile
	mkdir -p build/compiler
	rxc -n -o build/compiler/simula simula
	rxas-boot build/compiler/simula

build/%.rxas: examples/%.sim $(SIMC)
	./$(SIMC) $< $@

build/%.rxbin: build/%.rxas
	rxas $<

.SECONDARY:
test: $(SIMC) enquiries conformance ibmformat petstore petrush storage designators lifetimes runtime dispatch printers sequential direct
	sh tests/run.sh

.PHONY: ibmformat petstore petimport petrush rushimport storage control designators lifetimes runtime dispatch printers sequential direct
differential: petstore petrush control designators lifetimes runtime dispatch printers sequential direct
conformance differential ibmprobes ibmformat petstore petrush storage control designators lifetimes runtime dispatch printers sequential direct: $(SIMC) build/check.rxbin
	sh tests/check $@

petimport: build/check.rxbin
	pdftotext -fixed 6.84 "$(PDF)" build/petstore-jes.txt
	sh tests/check petimport

rushimport: build/check.rxbin
	pdftotext -fixed 6.84 "$(PDF)" build/petrush-jes.txt
	sh tests/check rushimport

jesimport: build/check.rxbin
	pdftotext -fixed 6.84 "$(PDF)" build/jes2.txt
	sh tests/check jesimport

build/check.rxbin: tests/check.crexx
	mkdir -p build
	rxc -o build/check tests/check.crexx
	rxas build/check

.PHONY: compat cases seven precision hercules
cases: $(SIMC) build/check.rxbin
	sh tests/check cases

compat: cases
	sh tests/check compat

seven: $(SIMC) build/check.rxbin
	sh tests/check seven

precision hercules: build/check.rxbin
	sh tests/check $@

.PHONY: appendix
INDEX_DECK ?= doc/programming_guide_360/jcl/appendix-i.jcl
appendix: $(SIMC)
	sh tests/ibm/appendix.sh "$(INDEX_DECK)"

.PHONY: enquiries
enquiries: $(SIMC)
	sh tests/enquiries/run.sh

.PHONY: cim-compat cim-corpus
cim-corpus: $(SIMC) build/check.rxbin hashkeys
	sh tests/check cim-corpus

cim-compat: $(SIMC) hashkeys
	sh tests/check-cim

.PHONY: hashkeys
hashkeys: build/hashkeys/hashkey.smi

build/hashkeys/listval.smi: examples/listval.sim $(SIMC)
	mkdir -p build/hashkeys
	./$(SIMC) --cim --module $< $@

build/hashkeys/hashkey.smi: tests/compat/sources/abstract-type-1.simula build/hashkeys/listval.smi
	{ echo 'EXTERNAL CLASS LISTVAL;'; cat $<; } > build/hashkeys/hashkey.sim
	./$(SIMC) --cim --lib build/hashkeys --module build/hashkeys/hashkey.sim $@

build/treemap-bench.rxbin: tests/treemap-bench.crexx
	mkdir -p build
	rxc -o build/treemap-bench tests/treemap-bench.crexx
	rxas build/treemap-bench

# Local macOS releases use the current user's Keychain.
.PHONY: sign notarize release
sign notarize release:
	SDK_BIN="$(SDK_BIN)" bash .github/scripts/sign-macos.sh $@

.PHONY: sign-intel notarize-intel release-intel sign-universal notarize-universal release-universal
sign-intel notarize-intel release-intel:
	bash .github/scripts/sign-macos.sh $(firstword $(subst -, ,$@)) x86_64
sign-universal notarize-universal release-universal:
	bash .github/scripts/sign-macos.sh $(firstword $(subst -, ,$@)) universal

.PHONY: publish publish-preview
publish publish-preview:
	bash .github/scripts/publish.sh $@

.PHONY: publish-linux-arm64 publish-linux-arm64-preview publish-linux-x64 publish-linux-x64-preview
publish-linux-arm64 publish-linux-arm64-preview publish-linux-x64 publish-linux-x64-preview:
	bash .github/scripts/publish-linux.sh $@

.PHONY: wasi test-wasi
# Some emsdk PATH entries contain a directory named cmake. Resolve the
# executable through the shell before GNU Make launches the build.
CMAKE ?= $(shell command -v cmake)
# zsh can pass a literal ~/ in make command-line assignments.
ifdef CREXX_BUILD
override CREXX_BUILD := $(patsubst ~/%,$(HOME)/%,$(CREXX_BUILD))
else
CREXX_BUILD = $(abspath $(SDK_BIN)/..)
endif
ifdef CREXX_SOURCE
override CREXX_SOURCE := $(patsubst ~/%,$(HOME)/%,$(CREXX_SOURCE))
else
CREXX_SOURCE = $(shell sed -n 's/^CMAKE_HOME_DIRECTORY:INTERNAL=//p' "$(CREXX_BUILD)/CMakeCache.txt")
endif

# Ninja calls emcc directly, bypassing Homebrew's Python selection wrapper.
# Search past Xcode's Python 3.9 while respecting an explicit SDK interpreter.
WASI_PYTHON = $(shell IFS=:; for dir in $$PATH; do \
	for py in "$$dir"/python3 "$$dir"/python3.1[0-9]; do \
		if test -x "$$py" && "$$py" -c 'import sys; sys.exit(sys.version_info < (3, 10))' 2>/dev/null; then \
			printf '%s' "$$py"; exit 0; \
		fi; \
	done; \
done)
wasi wasi-configure build/wasi/runner/vm/librxlean_forge_wasm.a build/wasi/simc.wasm: export EMSDK_PYTHON ?= $(WASI_PYTHON)

.PHONY: wasi-compiler
wasi-compiler: build/wasi/simc.wasm

.PHONY: wasi-configure
wasi-configure:
	@test -f "$(CREXX_SOURCE)/ports/single-threaded/CMakeLists.txt" || { echo "Set CREXX_SOURCE and CREXX_BUILD (see README.md)"; exit 1; }
	emcmake "$(CMAKE)" -S wasi -B build/wasi/runner -G Ninja -DCMAKE_BUILD_TYPE=Release -DCREXX_SOURCE="$(abspath $(CREXX_SOURCE))" -DCREXX_GENERATED_DIR="$(CREXX_BUILD)/generated"

WASM_RUNTIME ?= $(firstword $(wildcard $(SDK_BIN)/librxlean_forge_wasm.a) build/wasi/runner/vm/librxlean_forge_wasm.a)
build/wasi/runner/vm/librxlean_forge_wasm.a: wasi-configure
	"$(CMAKE)" --build build/wasi/runner --target rxlean_forge_lib

wasi: wasi-compiler wasi-configure
	xxd -i < "$(SDK_BIN)/library.rxbin" > build/wasi/runner/library.inc.tmp
	@cmp -s build/wasi/runner/library.inc.tmp build/wasi/runner/library.inc || mv build/wasi/runner/library.inc.tmp build/wasi/runner/library.inc
	"$(CMAKE)" --build build/wasi/runner --target simrun
	cp build/wasi/runner/simrun.wasm build/wasi/
	python3 wasi/package.py "$(CREXX_SOURCE)"

build/wasi/simula.rxbin: simula.crexx wasi/frontend.awk Makefile
	mkdir -p build/wasi
	awk -f wasi/frontend.awk simula.crexx > build/wasi/simula.crexx
	rxc -n -o build/wasi/simula.rxas build/wasi/simula.crexx
	rxas-boot build/wasi/simula

build/wasi/simc.wasm: build/wasi/simula.rxbin wasi/emcc.sh wasi/unsupported.c $(WASM_RUNTIME)
	rxforge --target=wasi --wasm-runtime "$(abspath $(WASM_RUNTIME))" --cc "$(CURDIR)/wasi/emcc.sh" --no-stdlib -O1 -o $@ build/wasi/simula.rxbin "$(SDK_BIN)/library.rxbin"

test-wasi: wasi $(SIMC)
	./$(SIMC) examples/recursive.sim build/wasi/native.rxas
	wasmtime build/wasi/simc.wasm < examples/recursive.sim > build/wasi/recursive.rxas
	diff -u build/wasi/native.rxas build/wasi/recursive.rxas
	! echo 'begin @ end' | wasmtime build/wasi/simc.wasm > build/wasi/error.log
	grep 'SIM525 E' build/wasi/error.log
	wasmtime build/wasi/simrun.wasm < build/wasi/recursive.rxas > build/wasi/recursive.actual
	printf '5040/7\n' | diff -u - build/wasi/recursive.actual
	wasmtime build/wasi/simc.wasm < examples/utf8.sim > build/wasi/utf8.rxas
	wasmtime build/wasi/simrun.wasm < build/wasi/utf8.rxas > build/wasi/utf8.actual
	grep -Fx 'é中😀' build/wasi/utf8.actual

.PHONY: help
help:
	@printf '%s\n' \
	  'Usage: make [target ...] [VARIABLE=value ...]' \
	  '' \
	  'Build' \
	  '  all (default)          Build simc using the Git version or VERSION=x.y.z' \
	  '  build/NAME.rxas        Compile examples/NAME.sim to assembly' \
	  '  build/NAME.rxbin       Assemble the example for rxvm' \
	  '  clean                  Remove generated files, keeping SDKs and packages' \
	  '' \
	  'WebAssembly' \
	  '  wasi                   Build offline editor and WASI ZIP in build/wasi' \
	  '  wasi-compiler          Build only simc.wasm' \
	  '  test-wasi              Compare with native simc and test with Wasmtime' \
	  '  Optional paths: CREXX_SOURCE CREXX_BUILD CMAKE' \
	  '' \
	  'Verification' \
	  '  test                   Run the standard regression suite' \
	  '  verify                 Run extended checks and compare baselines (-j5 optional)' \
	  '  conformance enquiries  Language rules and environmental enquiries' \
	  '  differential ibmprobes Recorded IBM comparisons and extra probes' \
	  '  ibmformat petstore petrush storage control designators lifetimes' \
	  '  runtime dispatch printers sequential direct   Individual regression suites' \
	  '  cases compat           Compatibility cases and default report' \
	  '  cim-corpus cim-compat  Cim corpus and focused tests' \
	  '  hashkeys seven         Separate compilation and book examples' \
	  '  precision hercules     Arithmetic measurements and emulator comparison' \
	  '  appendix               IBM guide index builder (INDEX_DECK=file.jcl)' \
	  '  jesimport petimport rushimport   Import a JES listing with PDF=file.pdf' \
	  '' \
	  'macOS packages in build/dist (use VERSION=x.y.z before tagging)' \
	  '  sign                   Build and sign for the host' \
	  '  notarize               Submit existing signed archives to Apple' \
	  '  release                Build, sign and notarize' \
	  '  Append -intel or -universal to any of these three targets.' \
	  '' \
	  'GitHub releases (VERSION=x.y.z required)' \
	  '  publish-preview        Check notarized macOS packages locally' \
	  '  publish                Push tag if needed and create a GitHub draft' \
	  '  publish-linux-x64      Attach tagged Linux x64 packages to a release' \
	  '  publish-linux-arm64    Attach tagged Linux ARM64 packages to a release' \
	  '  Append -preview to a Linux target to download and check without uploading.' \
	  '' \
	  'Settings: CC SDK_BIN SIGN_IDENTITY NOTARY_PROFILE' \
	  '          RELEASE_ARCH=universal (default), arm64 or x86_64' \
	  'Programming Guide, Appendix C: doc/simula_programming_guide/source.md'
