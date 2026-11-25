# Rule: git and pull requests

- Branch per feature: `feat/FEAT-001-user-login`, `fix/...`, `chore/...`. Never commit directly to `main`.
- Conventional Commits: `feat(api): add login endpoint`, `fix(web): handle empty state`, `chore: bump deps`, `docs:`, `test:`, `refactor:`, `ci:`.
- Small, reviewable commits; each leaves `./scripts/sdlc gates` green.
- A PR contains: the feature id, what changed and why, the verification report summary, contract changes called out, and a screenshot of every state of a changed screen next to its design reference, with the differences listed. The PR template asks for these.
- Never force-push a shared branch. Never commit `.env`, keys, or build output.
- Releases are tags `vMAJOR.MINOR.PATCH` on `main`.
