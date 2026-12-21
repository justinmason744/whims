# Whims developer tasks. Run `make help` for a list.

SCHEME     ?= Whims
PROJECT    ?= Whims.xcodeproj
SIMULATOR  ?= iPhone 17
# Tests run on $(SIMULATOR) on the newest iOS runtime installed, else the first iPhone there
# (scripts/simulator-id.sh), so the same target works locally and on CI runners.
DERIVED    ?= .build/DerivedData

.PHONY: help bootstrap project lint format test-core test test-ui record-snapshots clean

help: ## List targets
	@grep -E '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*## "}; {printf "  %-12s %s\n", $$1, $$2}'

bootstrap: ## Install lint tools and create Config.xcconfig
	@command -v brew >/dev/null || { echo "Homebrew is required: https://brew.sh"; exit 1; }
	@command -v swiftlint >/dev/null || brew install swiftlint
	@command -v swiftformat >/dev/null || brew install swiftformat
	@test -f Config.xcconfig || { cp Config.example.xcconfig Config.xcconfig; echo "Created Config.xcconfig (fake data until keys are added)"; }

project: ## Regenerate Whims.xcodeproj from project.yml (needs XcodeGen)
	@command -v xcodegen >/dev/null || brew install xcodegen
	xcodegen generate

lint: ## Check style (fails on warnings)
	swiftformat --lint .
	swiftlint lint --strict

format: ## Fix style in place
	swiftformat .
	swiftlint lint --fix

test-core: ## Run WhimsCore tests (no simulator)
	cd Packages/WhimsCore && swift test

test: ## Build and test the app and WhimsUI on an iOS 26 simulator
	@set -eo pipefail; \
	id=$$(scripts/simulator-id.sh "$(SIMULATOR)"); \
	xcrun simctl list devices | grep "$$id" | sed 's/^ */Simulator: /'; \
	xcodebuild test \
		-project $(PROJECT) \
		-scheme $(SCHEME) \
		-destination "platform=iOS Simulator,id=$$id" \
		-derivedDataPath $(DERIVED) \
		CODE_SIGNING_ALLOWED=NO

test-ui: ## Run WhimsUI snapshot tests on an iOS simulator
	@$(MAKE) --no-print-directory _snapshots RECORD=never

record-snapshots: ## Re-record WhimsUI snapshot references, then review the diff
	@$(MAKE) --no-print-directory _snapshots RECORD=all

_snapshots:
	@set -eo pipefail; \
	id=$$(scripts/simulator-id.sh "$(SIMULATOR)"); \
	xcrun simctl list devices | grep "$$id" | sed 's/^ */Simulator: /'; \
	cd Packages/WhimsUI && \
	TEST_RUNNER_SNAPSHOT_TESTING_RECORD=$(RECORD) \
	TEST_RUNNER_SNAPSHOT_ARTIFACTS="$(CURDIR)/.build/snapshot-failures" \
	xcodebuild test \
		-scheme WhimsUI \
		-destination "platform=iOS Simulator,id=$$id" \
		-derivedDataPath "$(CURDIR)/$(DERIVED)-ui" \
		-only-testing:WhimsUISnapshotTests \
		CODE_SIGNING_ALLOWED=NO

clean: ## Remove build products
	rm -rf .build $(DERIVED)
	cd Packages/WhimsCore && swift package clean 2>/dev/null || true
	cd Packages/WhimsUI && swift package clean 2>/dev/null || true
	xcodebuild clean -project $(PROJECT) -scheme $(SCHEME) >/dev/null
