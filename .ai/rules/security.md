# Rule: security

- **Secrets**: never in the repo, logs, tests or prompts. Config via environment variables; `.env.example` documents names with safe development defaults only. `./scripts/sdlc secrets` is a required gate.
- **Input**: validate at the boundary with typed schemas (length, range, format). Reject, don't sanitise and continue. Never build SQL/shell/HTML from input by string concatenation.
- **Errors**: return stable error payloads; never leak stack traces, SQL, file paths or internal ids.
- **AuthN/Z**: deny by default. Check permission on the server for every request; the client UI is not a control.
- **Dependencies**: add only what you need, pinned by range in the manifest. There is no audit gate for a Dart project. The Dart SDK has no dependency audit, so read every change to `pubspec.lock` yourself.
- **Containers**: run as a non-root user, minimal base images, no build tools in the final stage, health checks defined.
- **Logging**: structured, no personal data or tokens.
- **Pipelines**: workflows use least-privilege `permissions`, pinned major versions of actions, and GitHub Environment secrets for deploys. Agents may not edit workflows.
