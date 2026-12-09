CRYSTAL ?= crystal
BIN = ara330-bin

test:
	$(CRYSTAL) spec

build:
	$(CRYSTAL) build src/main.cr -o $(BIN) --release

demo: build
	./$(BIN) demo

version: build
	./$(BIN) --version

assets: build
	./$(BIN) tabela-svg > assets/tabela.svg
	python3 tools/make_gifs.py

.PHONY: test build demo version assets
