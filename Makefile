.PHONY: all build test clean

HLC ?= hlc

all: build

build:
	mkdir -p build
	$(HLC) -c -O2 -I src src/lib.hln -o build/hlgpu.o

test:
	$(HLC) test -I src tests/hlgpu_test.hln

clean:
	rm -rf build
