# Whims developer tasks. Run `make help` for a list.

SCHEME     ?= Whims
PROJECT    ?= Whims.xcodeproj
SIMULATOR  ?= iPhone 17
OS         ?= 26.0
DESTINATION = platform=iOS Simulator,name=$(SIMULATOR),OS=$(OS)
DERIVED    ?= .build/DerivedData

.PHONY: help bootstrap lint format test-core test clean

help: ## List targets
	@grep -E '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*## "}; {printf "  %-12s %s\n", $$1, $$2}'

bootstrap: ## Install lint tools and create Config.xcconfig
	@command -v brew >/dev/null || { echo "Homebrew is required: https://brew.sh"; exit 1; }
	@command -v swiftlint >/dev/null || brew install swiftlint
	@command -v swiftformat >/dev/null || brew install swiftformat
	@test -f Config.xcconfig || { cp Config.example.xcconfig Config.xcconfig; echo "Created Config.xcconfig (fake data until keys are added)"; }

lint: ## Check style (fails on warnings)
	swiftformat --lint .
	swiftlint lint --strict

format: ## Fix style in place
	swiftformat .
	swiftlint lint --fix

test-core: ## Run WhimsCore tests (no simulator)
	cd Packages/WhimsCore && swift test

test: ## Build and test the app on an iOS 26 simulator
	set -o pipefail && xcodebuild test \
		-project $(PROJECT) \
		-scheme $(SCHEME) \
		-destination "$(DESTINATION)" \
		-derivedDataPath $(DERIVED) \
		CODE_SIGNING_ALLOWED=NO

clean: ## Remove build products
	rm -rf .build $(DERIVED)
	cd Packages/WhimsCore && swift package clean 2>/dev/null || true
	xcodebuild clean -project $(PROJECT) -scheme $(SCHEME) >/dev/null
