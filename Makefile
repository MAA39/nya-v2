.DEFAULT_GOAL := help

help:
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-12s\033[0m %s\n", $$1, $$2}'

project: ## Regenerate Nya.xcodeproj from project.yml
	xcodegen generate

build: project ## Build (Debug, unsigned)
	xcodebuild -scheme Nya -configuration Debug build

run: build ## Build + launch
	open build/Build/Products/Debug/Nya.app

test: project ## Run unit tests
	xcodebuild test -scheme Nya -only-testing:NyaCoreTests -destination 'platform=macOS' 2>&1 | tail -20

stop: ## Quit the running app
	@osascript -e 'tell application "Nya" to quit' 2>/dev/null || true

clean: ## Remove build/ and the generated project
	rm -rf build/ Nya.xcodeproj

.PHONY: help project build run test stop clean
