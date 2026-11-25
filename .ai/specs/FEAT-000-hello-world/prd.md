# FEAT-000: Hello World

Status: Accepted. This is the worked example every new PRD follows. Copy its shape, not its content. Its code and tests already ship with the project, so `./scripts/sdlc implement` has nothing to build for it: run `./scripts/sdlc verify` to see it proven, and `./scripts/sdlc new <slug>` to start a feature of your own.

## 1. Objective
Prove the whole pipeline end to end (code, tests, running system, deploy) with the smallest possible feature: a mobile screen that greets the user, by the name typed into a field.

## 2. User stories & acceptance criteria
- **AC-001** Given the mobile app has launched, when its first screen shows, then it displays the greeting `Hello, World!`.
- **AC-002** Given the first screen is showing, when the user types `Ada` into the name field, then it displays `Hello, Ada!`.
- **AC-003** Given the first screen is showing, when the user types a name longer than 50 characters, then the name is ignored and the screen shows `Hello, World!`.

## 3. Permissions & roles
None: the screen is public and read-only.

## 4. Data & validation
- `name`: the text of the name field. Surrounding spaces are removed; it is used only when it is then 1 to 50 characters long. Anything else (missing, blank, longer than 50) is ignored and the greeting is for `World`.
- The greeting is always `Hello, <name>!`.

## 5. Contract impact
None. This project has no separate API: the Flutter app computes the greeting itself.

## 6. UI & design
- **Design source**: none: there is no design file yet, so the screen follows the default look in `.ai/design/tokens.json`.
- **Screens & states**: the mobile screen is one centred card (the greeting as its heading), above a name field.
- **Components**: `HelloCard`, the only one.
- **Tokens**: none new. The card takes its colours, spacing, radius and type size from `.ai/design/tokens.json`.
- **Copy**: the greeting is `Hello, <name>!`.
- **Responsive & accessibility**: the greeting is a real heading and the colour tokens keep their contrast in the light and the dark theme.

## 7. API integration
No API calls.

## 8. Out of scope
Authentication, persistence, localization, and any API or database.

## 9. Verification map
See `acceptance.json`. All three criteria are proven by running the app's named widget tests (`flutter test --plain-name "AC-001"`), so a name that matches no test fails the check.
