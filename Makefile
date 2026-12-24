.PHONY: all test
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
test: build/simula.rxbin
	sh tests/run.sh

.PHONY: compat
compat: build/simula.rxbin
	python3 tests/numeric.py
	python3 -B tests/modes.py
	python3 tests/file_io.py
	python3 tests/compat/run.py

.PHONY: seven
seven: build/simula.rxbin
	python3 tests/seven/run.py
