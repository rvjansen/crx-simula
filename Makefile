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
	rxc -i build/compiler -o build/compiler/simc build/compiler/simc
	rxas-boot build/compiler/simc

# Keep downloaded SDKs, packaged toolchains and unrelated work in build/.
TEST_STEMS := 1047 bad bounds cards concat-fixed env-ebcdic forced solve-ebcdic
BUILD_STEMS := simc simula check $(TEST_STEMS) $(basename $(notdir $(wildcard examples/*.sim tests/*.sim)))

.PHONY: clean
clean:
	@$(RM) build/treemap.smi
	@$(RM) build/hashkeys/listval.smi build/hashkeys/hashkey.sim build/hashkeys/hashkey.smi
	@rmdir build/hashkeys 2>/dev/null || true
	@$(RM) simc simc.exe build/compiler/simc.crexx build/compiler/simc.crexx.tmp build/compiler/simc.rxas build/compiler/simc.rxbin build/compiler/simula.rxas build/compiler/simula.rxbin
	@rmdir build/compiler 2>/dev/null || true
	@$(RM) $(foreach ext,rxas rxbin actual expected,$(addsuffix .$(ext),$(addprefix build/,$(BUILD_STEMS))))
	@$(RM) $(addprefix build/,$(addsuffix .sim,$(TEST_STEMS))) build/bounds.log build/error.log
	@$(RM) build/compatibility.tsv build/cim-compatibility.tsv build/ibm.txt build/jes2.txt build/petstore-jes.txt build/petrush-jes.txt
	@rmdir build 2>/dev/null || true

.PHONY: verify
verify: test differential compat cim-corpus cim-compat seven ibmprobes
	diff -u tests/compat/current.tsv build/compatibility.tsv
	diff -u tests/compat/cim.tsv build/cim-compatibility.tsv

build/compiler/simula.rxbin: simula.crexx
	mkdir -p build/compiler
	rxc -o build/compiler/simula simula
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
	rxc -o build/check tests/check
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
	rxc -o build/treemap-bench tests/treemap-bench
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
