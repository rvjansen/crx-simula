.PHONY: all test conformance differential jesimport ibmprobes
all: build/simula.rxbin

.PHONY: verify
verify: test differential compat seven ibmprobes
	diff -u tests/compat/current.tsv build/compatibility.tsv

build/simula.rxbin: simula.crexx
	mkdir -p build
	rxc -o build/simula simula
	rxas build/simula

build/%.rxas: examples/%.sim build/simula.rxbin
	./simc $< $@

build/%.rxbin: build/%.rxas
	rxas $<

.SECONDARY:
test: build/simula.rxbin enquiries conformance ibmformat petstore petrush storage designators lifetimes runtime dispatch printers sequential direct
	sh tests/run.sh

.PHONY: ibmformat petstore petimport petrush rushimport storage control designators lifetimes runtime dispatch printers sequential direct
differential: petstore petrush control designators lifetimes runtime dispatch printers sequential direct
conformance differential ibmprobes ibmformat petstore petrush storage control designators lifetimes runtime dispatch printers sequential direct: build/simula.rxbin build/check.rxbin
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
cases: build/simula.rxbin build/check.rxbin
	sh tests/check cases

compat: cases
	sh tests/check compat

seven: build/simula.rxbin build/check.rxbin
	sh tests/check seven

precision hercules: build/check.rxbin
	sh tests/check $@

.PHONY: appendix
INDEX_DECK ?= ../jcl/appendix-i.jcl
appendix: build/simula.rxbin
	sh tests/ibm/appendix.sh "$(INDEX_DECK)"

.PHONY: enquiries
enquiries: build/simula.rxbin
	sh tests/enquiries/run.sh
