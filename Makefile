.PHONY: all test conformance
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
test: build/simula.rxbin conformance
	sh tests/run.sh

conformance: build/simula.rxbin build/check.rxbin
	sh tests/check conformance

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
