# Thin wrappers so humans and agents share one vocabulary. All logic is in scripts/sdlc.py.
.DEFAULT_GOAL := help
SDLC := ./scripts/sdlc

.PHONY: help setup doctor verify gates facts loop new feature spec implement sync report secrets

help: ## List targets
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-10s\033[0m %s\n", $$1, $$2}'

setup: ## Install dependencies for every component
	$(SDLC) setup

doctor: ## Check the toolchain
	$(SDLC) doctor

gates: ## Lint, types, unit tests, build, contract, security (no running system)
	$(SDLC) gates

facts: ## Check PRD acceptance criteria against the running system
	$(SDLC) facts

verify: ## Everything CI runs: gates + facts. "Done" means this is green.
	$(SDLC) verify

loop: ## verify -> heal -> verify until green (uses sdlc.agent.command, else you)
	$(SDLC) loop

new: ## Create a feature spec:  make new name=user-login
	$(SDLC) new $(name)

feature: ## PRD -> Code -> Test for one feature:  make feature name=FEAT-001
	$(SDLC) feature $(name)

spec: ## Draft prd.md + acceptance.json from a document with your agent:  make spec file=requirements.pdf
	$(SDLC) spec $(file)

implement: ## Spec (prd.md + acceptance.json) to verified code with your agent:  make implement name=FEAT-001
	$(SDLC) implement $(name)

sync: ## Install dependencies if a manifest changed
	$(SDLC) sync

report: ## Print the latest evidence report
	$(SDLC) report

secrets: ## Scan for committed secrets
	$(SDLC) secrets
