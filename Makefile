APP = build/LeafTranslate.app
BIN = $(APP)/Contents/MacOS/LeafTranslate
ARCHS ?= $(shell uname -m)
TARGETS = $(addprefix build/leaf-,$(ARCHS))
SOURCES = $(wildcard Sources/*.swift)

.PHONY: all test zip
all: $(BIN)

build/leaf-%: $(SOURCES)
	mkdir -p build
	xcrun swiftc -target $*-apple-macosx15.0 -O $(SOURCES) -o $@

build/Leaf.icns: Tools/Icon.swift
	mkdir -p build/Leaf.iconset
	xcrun swift Tools/Icon.swift build/Leaf.iconset
	iconutil -c icns build/Leaf.iconset -o $@

$(BIN): $(TARGETS) Info.plist build/Leaf.icns Makefile FORCE
	@set -eu; stage=$$(mktemp -d); app="$$stage/LeafTranslate.app"; \
	mkdir -p "$$app/Contents/MacOS" "$$app/Contents/Resources"; \
	cp -X Info.plist "$$app/Contents/"; \
	cp -X build/Leaf.icns "$$app/Contents/Resources/"; \
	lipo -create $(TARGETS) -output "$$app/Contents/MacOS/LeafTranslate"; \
	codesign --force --sign - "$$app"; \
	codesign --verify --strict "$$app"; \
	ditto --norsrc "$$app" "$(APP)"; \
	rm -rf "$$stage"

.PHONY: FORCE
FORCE:

test:
	mkdir -p build
	xcrun swiftc Sources/Core.swift Tests/CoreTests.swift -o build/CoreTests
	build/CoreTests

zip: all
	ditto -c -k --norsrc --keepParent $(APP) build/LeafTranslate.zip
