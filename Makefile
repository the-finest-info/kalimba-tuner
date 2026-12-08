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
