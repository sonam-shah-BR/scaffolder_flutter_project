## What and why
<!-- One paragraph. Link the feature: FEAT-xxx -->

## Evidence
- [ ] `./scripts/sdlc verify` exits 0 on the final commit
- Report summary (paste from `.ai/evidence/latest/report.md`):

```text

```

## Spec and contract
- [ ] Every acceptance criterion of the feature is PASS in the traceability table (none SKIP)
- [ ] `.ai/sdlc.json`, `scripts/sdlc*` and `.github/workflows/` are untouched (or: a human asked for it)

## UI and design (delete this section when nothing a person can see changed)
- [ ] A screenshot of every state (loading, empty, error, success) next to its reference image from the PRD's `design/` folder
- [ ] Differences from the design, listed (even ones left on purpose): 
- [ ] New or changed tokens in `.ai/design/tokens.json`, and why (or: none)
- [ ] No hard-coded colour, spacing, radius or font size (`./scripts/sdlc design check` is green)

## API integration (delete this section when nothing calls an API)
- [ ] Every operation called is in the PRD's API integration section and in the documentation (`./scripts/sdlc api show METHOD /path`)
- [ ] Each documented error the screen can cause is shown to the user, and has a test with a documented response body
- [ ] No address or credential in the code; new settings are in `.env.example` (and `docker-compose.yml`)
- [ ] Documentation that looked wrong or out of date, listed (or: none)

## Risk and rollout
<!-- New env vars/secrets, migrations, backwards compatibility, rollback plan -->
