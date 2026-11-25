---
name: implement-feature
description: Implement a specified feature in small test-first vertical slices until the verification loop is green. Use after the PRD exists.
---

# Implement a feature

## Before you start
- Read `AGENTS.md`, `.ai/rules/*`, and the feature's `prd.md` + `acceptance.json`.
- Run `./scripts/sdlc gates` once: you need a green baseline so new failures are yours.

## Loop (repeat per acceptance criterion)
1. **Red**: write the smallest failing test for one AC (unit, or an API test). Run it; confirm it fails for the right reason.
2. **Green**: the simplest code that passes. Handlers thin; logic in services; data access in repositories.
3. **Refactor**: remove duplication, improve names. Tests stay green.
4. `./scripts/sdlc gates` (fast feedback), commit with a Conventional Commit message.

## Then
5. Add or refine the `acceptance.json` checks for the AC you just finished.
6. `./scripts/sdlc verify`. Red? Follow the fix-failing-gate skill. Green? Open the PR with the report summary.

## Conventions
- Mobile (`mobile/`): see `.ai/rules/mobile-flutter.md`.
- Anything a person can see: follow `.ai/skills/implement-ui/SKILL.md` and `.ai/rules/design.md`. Colours, spacing, radius and type sizes come from `.ai/design/tokens.json`, never from literal values.
- Config via environment variables only; add new ones to `.env.example` and `docker-compose.yml`.
- No `TODO` without an issue reference; no dead code; no commented-out code.

## Done when
`./scripts/sdlc verify` exits 0 and every AC of the feature is PASS in the report.
