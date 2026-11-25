---
name: write-fact-checks
description: Write acceptance.json checks that prove each PRD acceptance criterion against the running system (http, cmd, file). Use whenever you add or change acceptance criteria.
---

# Write fact checks

A *fact check* turns one acceptance criterion into something the loop executes. If it can't fail, it isn't a check.

## Check anatomy
```json
{
  "id": "CHK-010",
  "name": "The plans screen lists the Pro plan",
  "covers": ["AC-012"],
  "type": "cmd",
  "cwd": "mobile",
  "run": "flutter test test/ui/plans_page_test.dart --plain-name \"AC-012\"",
  "stdoutContains": ["All tests passed!"],
  "expectExit": 0
}
```

## Types
- **cmd**: `run`, `cwd`, `expectExit` (default 0), `stdoutContains`, optional `pathPrepend`. A mobile app has no address to call, so its checks run a test **by name**: `flutter test test/ui/plans_page_test.dart --plain-name "AC-012"` with `cwd` set to `mobile`. Put the criterion's id in the test's name, so a name that matches nothing fails (`flutter test` exits non-zero when no test ran), and add `"stdoutContains": ["All tests passed!"]` so a skipped test cannot pass either.
- **file**: `path`, `exists`, `contains` (list), `regex`.

## JSON matchers
Exact values, or `"$exists"`, `"$type:string|number|boolean|array|object|null"`, `"$re:<regex>"`. Objects match as subsets.

## Rules of thumb
- Assert what the AC says, no more, no less: over-specifying makes checks brittle.
- Cover unhappy paths with their exact status codes.
- A check needing something the runtime might not have (`db`) declares `"needs": ["db"]`. It is reported as SKIP (never pass) where unavailable.
- Mutating checks (POST/PUT/DELETE) must be repeatable: use unique ids or clean up, because they also run in CI and against deployed environments.
- Never loosen a check to make it pass. If the check is wrong, the spec is wrong: raise it.
