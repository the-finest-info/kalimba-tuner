# The contract tasks of the swift-spm profile; `make check` is the quality gate.
.PHONY: check typecheck lint format-check test blackbox validate-specs

check: typecheck lint format-check test validate-specs

typecheck:
	swift build --build-tests

lint:
	swiftlint lint --strict --quiet

format-check:
	swift format lint --strict --recursive Package.swift Sources Tests

test:
	mkdir -p build/test
	swift test --skip BlackboxTests --xunit-output build/test/junit.xml

# The built app as a separate process (ADR-3), in the release configuration the owner runs:
# the debug build needs 30 s for the 21-key journey, the release build about 1 s.
blackbox:
	swift build -c release
	BLACKBOX_COMMAND="$$(swift build -c release --show-bin-path)/KalimbaTuner" swift test --filter BlackboxTests

validate-specs:
	.agents/skills/spec-system/bin/validate-specs

# The app and its zip (NFR-6), on the owner's Mac and in the release. The version is the latest
# tag (0.0.0 before the first) unless `make dist VERSION=<version>` sets it; the build number
# counts the commits.
VERSION := $(or $(patsubst v%,%,$(shell git describe --tags --abbrev=0 2>/dev/null)),0.0.0)
BUILD := $(shell git rev-list --count HEAD)

.PHONY: dist
dist:
	swift build -c release --arch arm64
	rm -rf dist/KalimbaTuner.app
	mkdir -p dist/KalimbaTuner.app/Contents/MacOS dist/KalimbaTuner.app/Contents/Resources
	cp "$$(swift build -c release --arch arm64 --show-bin-path)/KalimbaTuner" dist/KalimbaTuner.app/Contents/MacOS/
	cp Sources/KalimbaTuner/Resources/* Sources/TunerCore/Resources/* dist/KalimbaTuner.app/Contents/Resources/
	sed -e 's/__VERSION__/$(VERSION)/' -e 's/__BUILD__/$(BUILD)/' Support/Info.plist >dist/KalimbaTuner.app/Contents/Info.plist
	codesign --force --sign - dist/KalimbaTuner.app
	rm -f dist/KalimbaTuner-*.zip
	cd dist && ditto -c -k --keepParent KalimbaTuner.app KalimbaTuner-$(VERSION).zip
