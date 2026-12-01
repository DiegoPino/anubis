VERSION= $(shell cat ./VERSION)
GO?= go
NPM?= npm

.PHONY: build assets deps lint prebaked-build test

all: build

deps:
	$(NPM) ci
	$(GO) mod download

assets: PATH:=$(PWD)/node_modules/.bin:$(PATH)
assets: deps
	$(GO) generate ./...
	/opt/homebrew/bin/bash ./wasm/scripts/build_wasm.sh
	/opt/homebrew/bin/bash ./wasm/scripts/build_wasm2js.sh
	/opt/homebrew/bin/bash ./web/build.sh
	/opt/homebrew/bin/bash ./xess/build.sh

build: assets
	$(GO) build -o ./var/anubis ./cmd/anubis
	$(GO) build -o ./var/robots2policy ./cmd/robots2policy
	@echo "Anubis is now built to ./var/anubis"

lint: assets
	$(GO) vet ./...
	$(GO) tool staticcheck ./...
	
prebaked-build:
	$(GO) build -o ./var/anubis -ldflags "-X 'github.com/TecharoHQ/anubis.Version=$(VERSION)'" ./cmd/anubis
	$(GO) build -o ./var/robots2policy -ldflags "-X 'github.com/TecharoHQ/anubis.Version=$(VERSION)'" ./cmd/robots2policy

test: assets
	$(GO) test ./...
