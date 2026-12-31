ICHOR_VERSION ?= 0.12.0
VERSION ?= 0.1.1
ICHOR := ./bin/ichor

UNAME_S := $(shell uname -s)
UNAME_M := $(shell uname -m)

ifeq ($(UNAME_S),Darwin)
  ICHOR_ASSET := ichor-$(ICHOR_VERSION)-darwin-arm64
else ifeq ($(UNAME_M),aarch64)
  ICHOR_ASSET := ichor-$(ICHOR_VERSION)-linux-arm64
else ifeq ($(UNAME_M),arm64)
  ICHOR_ASSET := ichor-$(ICHOR_VERSION)-linux-arm64
else
  ICHOR_ASSET := ichor-$(ICHOR_VERSION)-linux-x64
endif

.PHONY: setup check test build dist clean

setup:
	@mkdir -p bin
	@echo "Downloading $(ICHOR_ASSET)..."
	@curl -fsSL "https://github.com/yetone/ichor/releases/download/v$(ICHOR_VERSION)/$(ICHOR_ASSET)" -o "$(ICHOR)"
	@chmod +x "$(ICHOR)"
	@rm -rf runtime std
	@curl -fsSL "https://github.com/yetone/ichor/archive/refs/tags/v$(ICHOR_VERSION).tar.gz" | \
		tar -xz --strip-components=1 "ichor-$(ICHOR_VERSION)/runtime" "ichor-$(ICHOR_VERSION)/std"
	@$(ICHOR) --version

check:
	@$(ICHOR) check ks.ichor

test:
	@$(ICHOR) test ks.ichor

build:
	@mkdir -p bin
	@PATH=/nonexistent $(ICHOR) build ks.ichor -o bin/ks

dist: check test
	@mkdir -p dist
	@PATH=/nonexistent $(ICHOR) build ks.ichor --target macos-arm64 -o dist/ks-$(VERSION)-darwin-arm64
	@PATH=/nonexistent $(ICHOR) build ks.ichor --target linux-x64   -o dist/ks-$(VERSION)-linux-x64
	@PATH=/nonexistent $(ICHOR) build ks.ichor --target linux-arm64 -o dist/ks-$(VERSION)-linux-arm64
	@cd dist && (shasum -a 256 ks-$(VERSION)-* > SHA256SUMS.txt 2>/dev/null || sha256sum ks-$(VERSION)-* > SHA256SUMS.txt)
	@ls -lh dist/

clean:
	@rm -rf bin/ks dist
