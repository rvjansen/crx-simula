.PHONY: all test conformance differential jesimport ibmprobes
all: build/simula.rxbin

build/simula.rxbin: simula.crexx
	mkdir -p build
	rxc -o build/simula simula
	rxas build/simula

build/%.rxas: examples/%.sim build/simula.rxbin
	./simc $< $@

build/%.rxbin: build/%.rxas
	rxas $<

.SECONDARY:
test: build/simula.rxbin conformance ibmformat petstore
	sh tests/run.sh

.PHONY: ibmformat petstore petimport
differential: petstore
conformance differential ibmprobes ibmformat petstore: build/simula.rxbin build/check.rxbin
	sh tests/check $@

petimport: build/check.rxbin
	pdftotext -fixed 6.84 "$(PDF)" build/petstore-jes.txt
	sh tests/check petimport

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
