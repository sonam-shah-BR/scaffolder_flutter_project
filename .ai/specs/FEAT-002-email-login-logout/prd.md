# FEAT-002: Email Login and Logout

Status: Accepted (generated from scaffold_requirements.pdf; reviewed 2026-12-02: all assumptions accepted as drafted)

## 1. Objective
Let a TaskNest user sign in with their email and password against the TaskNest API, stay signed in between launches, sign out, and be sent back to Login when their session expires. This replaces FEAT-001's username sign-in and its local stand-in with the real API.

## 2. User stories & acceptance criteria
### Login screen (Source: §3 Login; mockups p.1)
- **AC-001** Given no sign-in token is stored, when the app launches, then the first screen is Login: the heading `TaskNest`, an `Email` field, a `Password` field, a `Sign in` button and a `Forgot password?` link. (Source: §3; mockups p.1 "Default"; FEAT-001 link kept by decision 2)
- **AC-002** Given Login is showing, when the user taps `Sign in` with an email that is not a valid email address (for example `demo@exam`), then `Enter a valid email` shows under the Email field and no sign-in request is sent. (Source: §3 AC-01; mockups p.1 "Field errors")
- **AC-003** Given Login is showing, when the user taps `Sign in` with the Email field empty or only spaces, then `Enter a valid email` shows under the Email field and no sign-in request is sent. (Source: §3 "Email and password are required")
- **AC-004** Given Login is showing, when the user taps `Sign in` with a password of 7 characters, then `Minimum 8 characters` shows under the Password field and no sign-in request is sent. (Source: §3 AC-01, "at least 8 characters"; mockups p.1 "Field errors")
- **AC-005** Given Login is showing, when the user taps `Sign in` with the Password field empty, then `Minimum 8 characters` shows under the Password field and no sign-in request is sent. (Source: §3 "Email and password are required")
- **AC-006** Given Login is showing, when the user taps `Sign in` with a valid email and a password of exactly 8 characters, then no field error shows and one sign-in request is sent with that email and password. (Source: §3 "at least 8 characters")
- **AC-007** Given the user has tapped `Sign in` with valid input, while the sign-in request is in progress, then the button shows a progress indicator instead of its label and tapping it again sends no second request. (Source: §3 AC-03; mockups p.1 "Signing in")
- **AC-008** Given the user signs in, when the API refuses the credentials (401), then Login stays open, shows `Incorrect email or password`, the Email field still holds the typed email, and the `Sign in` button is usable again. (Source: §3 AC-02; mockups p.1 "After a 401, button is restored")
- **AC-009** Given the user signs in, when the API answers 400, or the request fails with a server error, a timeout or no connection, then Login stays open, shows `Could not sign in. Try again.`, and the Email field still holds the typed email. (Source: §7 API integration below; ASSUMPTION A6)
- **AC-010** Given Login is showing, when the user signs in and the API accepts the credentials (200), then the `My tasks` screen opens. (Source: §3 AC-04; decision 1)
- **AC-011** Given Login is showing, when it first appears, then the password is hidden; when the user taps `Show password` it is shown; when the user then taps `Hide password` it is hidden again. (Source: FEAT-001 AC-008, kept by decision 2)
- **AC-012** Given Login is showing, when the user taps `Forgot password?`, then the message `Password reset is not available yet.` shows and Login stays open. (Source: FEAT-001 AC-009, kept by decision 2; §2 puts password reset out of scope)

### Staying signed in and signing out (Source: §3 Login; mockups p.2)
- **AC-013** Given the user signed in successfully and the app is restarted, when it launches, then `My tasks` opens without showing Login. (Source: §3 "A stored token skips login")
- **AC-014** Given `My tasks` is showing after sign-in, when the user presses Back, then the app does not return to Login. (Source: FEAT-001 AC-011, kept by decision 2; ASSUMPTION A9)
- **AC-015** Given `My tasks` is showing, when the user opens the overflow menu (`More options`) and taps `Log out`, then Login opens with empty fields. (Source: §3 "Logout ... returns to Login"; mockups p.2 "Overflow menu (...) contains Log out")
- **AC-016** Given the user has logged out, when the app is restarted, then it opens on Login. (Source: §3 "Logout removes the token")
- **AC-017** Given the user has logged out and Login is showing, when the user presses Back, then the app does not return to `My tasks`. (Source: §3 AC-05)
- **AC-018** Given `My tasks` is showing, when the user opens the overflow menu and taps `Open greeting`, then the Hello screen from FEAT-000 shows `Hello, World!`. (Source: FEAT-001 AC-010, kept by decision 2; ASSUMPTION A10)

### Session expired (Source: §7 Non-functional; mockups p.6)
- **AC-019** Given the user is signed in, when any request the app sends with the stored token is answered 401, then Login opens and shows `Session expired`. (Source: §7 "Any 401 after login ... opens Login with 'Session expired'"; mockups p.6 "Session expired")
- **AC-020** Given the user's session has expired as in AC-019, when the app is restarted, then it opens on Login. (Source: §7 "removes the token")

### Non-functional (Source: §7 Non-functional)
- **AC-021** Given Login or `My tasks` is showing, when its controls are measured, then every tappable control (fields, `Sign in`, `Forgot password?`, `Show password`, the overflow menu button and its items) is at least 48 x 48 dp. (Source: §7 "Touch targets are at least 48 dp")
- **AC-022** Given the system text size is set to 200%, when Login shows, then its text is drawn at the larger size, no layout overflows, and every control can be scrolled to and used. (Source: §7 "Text follows system font scaling")
- **AC-023** Given the user signs in, signs in with wrong credentials, and logs out, when everything the app wrote to its log during those steps is collected, then it contains neither the typed password nor the token the API returned. (Source: §7 "The token and password are never logged")

## 3. Permissions & roles
- Login is public. `My tasks` is reachable only with a stored token: at launch, a stored token opens `My tasks`; no token opens Login.
- `POST /auth/login` is unauthenticated. Every other TaskNest operation sends the stored token as `Authorization: Bearer <token>`; a 401 on any of them ends the session (AC-019).

## 4. Data & validation
- `email`: text, trimmed before it is checked and sent. Required; must be a valid email address (`LoginRequest.email`, format `email`). Error copy: `Enter a valid email`. ASSUMPTION A3: what counts as valid.
- `password`: text, not trimmed. Required; at least 8 characters (§3; `LoginRequest.password`, `minLength: 8`). Error copy: `Minimum 8 characters`. No maximum (none documented). Never logged, never stored.
- Validation runs when the user taps `Sign in`. ASSUMPTION A4: errors appear on submit, not while typing.
- `token` (from `LoginResponse.token`): stored in the platform's secure storage (iOS Keychain, Android Keystore-backed storage), never in plain preferences or files, and never logged. Removed on logout (AC-016) and on any 401 after login (AC-020).
- `user` (from `LoginResponse.user`): not shown and not stored by this feature. ASSUMPTION A7.
- API base URL: comes from configuration (a build-time value, see `.env.example`), defaulting to the documented server `https://api.tasknest.example.com/v1`. ASSUMPTION A5.

## 5. Contract impact
- Calls the TaskNest API for the first time: `POST /auth/login` (section 7). Adds a shared authenticated client that every later TaskNest feature uses: it adds the bearer token and turns any 401 into "session expired" (AC-019).
- Changed screens: Login now asks for `Email` instead of `Username`, has the heading `TaskNest` and the button `Sign in`, and signs in through the API instead of the `demo` / `demo1234` stand-in.
- New screen: `My tasks` (a shell: top bar with title and overflow menu, empty body). It replaces FEAT-001's Home screen.
- Removed: the Home screen (`Welcome, <username>!`) and the local stand-in sign-in.
- Kept from FEAT-001: `Forgot password?` and its message, the show/hide password toggle, the Hello screen (FEAT-000), and no way Back from the signed-in screen to Login.
- **This feature supersedes FEAT-001 criteria AC-001 to AC-007, AC-010 and AC-011** (username field, its messages, the stand-in, Home). Their tests and checks will fail once FEAT-002 is built. A person must retire them in `.ai/specs/FEAT-001-login-page/` (strike through, per `.ai/rules/prd.md`) before FEAT-002 is implemented. See open question Q1.
- New dependency: a secure-storage package for the token.

## 6. UI & design
- **Design source**: `design/scaffold_mockups.pdf` (from `scaffold_mockups.pdf`): p.1 "Login" (Default, Field errors, Signing in / wrong credentials), p.2 "Task list: main states" (only the top bar and overflow menu are in scope), p.6 "Session expired".
- **Screens & states**:
  - Login, idle (p.1 "Default"): heading `TaskNest`, `Email` field, `Password` field (hidden, with a show/hide icon button), `Sign in` button, `Forgot password?` link.
  - Login, field errors (p.1 "Field errors"): the error under its field, field outlined in the error colour.
  - Login, signing in (p.1 "Signing in"): the button shows a progress indicator and cannot be tapped; fields cannot be edited.
  - Login, refused (p.1): button restored; `Incorrect email or password` shown below the button in the error colour; Email keeps its value.
  - Login, failed (no mockup): `Could not sign in. Try again.` in the same place and style as the refused message. ASSUMPTION A6.
  - Login, session expired (p.6): Login idle, with a snackbar `Session expired`.
  - `My tasks` (p.2, top bar only): top bar with title `My tasks` and an overflow (`...`) button; its menu has `Log out` (and `Open greeting`, ASSUMPTION A10). The body is empty in this feature. ASSUMPTION A8.
- **Components**: reuses the app theme built from the tokens, FEAT-001's login form (fields, toggle, link, button with progress indicator) and the Hello screen (FEAT-000). New: the `My tasks` shell and its overflow menu.
- **Tokens**: none new. The mockups name primary `#3F51B5` and error `#C62828`; by decision 3 the existing tokens (`color.accent`, `color.danger`) are used instead, and `.ai/design/tokens.json` is not changed.
- **Copy**:
  - Login heading: `TaskNest`
  - Field labels: `Email`, `Password`
  - Button: `Sign in`
  - Link: `Forgot password?`; its message: `Password reset is not available yet.` (snackbar, as in FEAT-001)
  - Show/hide password button label and tooltip: `Show password` / `Hide password`
  - Field errors: `Enter a valid email`, `Minimum 8 characters`
  - Sign-in errors: `Incorrect email or password`; `Could not sign in. Try again.` (ASSUMPTION A6)
  - Session expired snackbar: `Session expired`
  - `My tasks` title: `My tasks`; overflow button label: `More options` (ASSUMPTION A11); menu items: `Log out`, `Open greeting`
- **Responsive & accessibility**: portrait phones (Android and iOS, §2). Touch targets at least 48 dp (AC-021). Text follows the system font size and the form scrolls so it stays usable at large text sizes and with the keyboard open (AC-022). `TaskNest` and `My tasks` are headings; every field has a visible label; error messages and `Session expired` are announced by the screen reader when they appear; errors are shown as text, never by colour alone.

## 7. API integration
- **Operations**:
  - `POST /auth/login`: signs the user in. Called by Login when `Sign in` is tapped with valid input (AC-006 to AC-010). Request body `LoginRequest` (`email`, `password`).
- **Documentation**: `tasknest-api` (`.ai/api/tasknest-api/openapi.yaml`, OpenAPI 3.0.3, "TaskNest API" 1.0.0).
- **Authentication**: `bearerAuth` (HTTP bearer, JWT). `POST /auth/login` needs none. Every later TaskNest request carries `Authorization: Bearer <token>`. A 401 on any of them removes the stored token and opens Login with `Session expired` (AC-019, AC-020). The documentation defines no 403. No operation in this feature uses the token yet; the first ones arrive with the task list (ASSUMPTION A12).
- **Failure behaviour** for `POST /auth/login`:
  - 401 `Error`: `Incorrect email or password`, Email kept (AC-008). The API's `message` is not shown.
  - 400 `Error`: `Could not sign in. Try again.` (AC-009; ASSUMPTION A6). Client-side validation should make this rare.
  - Server error (any other status), timeout, no connection: `Could not sign in. Try again.` (AC-009; ASSUMPTION A6). ASSUMPTION A13: the request times out after 15 seconds.
- **Data mapping**: `LoginResponse.token` is stored securely (section 4); a 200 whose `token` is missing or empty is treated as a failure (`Could not sign in. Try again.`). `LoginResponse.user` (`id`, `name`, `email`) is not used. `Error.code` and `Error.message` are not shown.

## 8. Out of scope
- The task list, its filters, paging, refresh and states (§4), create/edit (§5), task detail and delete (§6): later features. `My tasks` is an empty shell here.
- Sign-up, password reset, sharing, notifications, offline mode (§2 "Out of scope"). The `Forgot password?` link only shows its message.
- Landscape and tablets (§2 "Platform: ... phones, portrait").
- Not machine-verifiable here: that the token is held in the platform's secure storage (§3 "store the token securely"). The tests can only prove it survives a restart and is removed; the storage mechanism is for code review.
- Changing the design tokens to the mockup colours (decision 3).

## 9. Verification map
See `acceptance.json`. Every criterion is proven by a named Flutter test (`flutter test <file> --plain-name "AC-0xx"`), run against a stubbed TaskNest API, so a name that matches no test fails the check. The test files are new (`test/ui/sign_in_page_test.dart`, `test/ui/my_tasks_page_test.dart`, `test/session_test.dart`), so the ids do not collide with FEAT-001's tests in `test/ui/login_page_test.dart`.

## Decisions
1. After sign-in the app opens a `My tasks` shell (title, overflow menu with `Log out`, empty body). The task-list feature fills it later.
2. FEAT-001 parts that don't conflict with TaskNest are kept: the `Forgot password?` link and its message, the show/hide password toggle, the Hello screen, and no Back from the signed-in screen to Login. The username field, its messages, the `demo` stand-in and the Home screen are replaced.
3. The design tokens are not changed: the existing accent and danger colours are used, not the mockups' `#3F51B5` and `#C62828`.
4. Every ASSUMPTION (A1 to A13) is accepted as written.
5. Q1 answered: FEAT-001 AC-001 to AC-007, AC-010 and AC-011 are retired in FEAT-001's spec (commit bac892e).
6. Q2 answered: yes, a successful sign-in opens the empty `My tasks` screen until the task-list feature ships.
7. Q3 answered: no, a 401 on Login always shows the fixed `Incorrect email or password`, never the API's `Error.message`.

## Assumptions & open questions
- ASSUMPTION A1: The scope is §3 Login and the §7 rules (401 handling, touch targets, font scaling, no logging). §4 to §6 are separate features.
- ASSUMPTION A2: The heading is `TaskNest` and the button `Sign in`, as in the mockups (the document names neither).
- ASSUMPTION A3: A valid email is the trimmed text in the form `local@domain.tld`: one `@`, no spaces, and a dot in the domain (so `demo@exam` is refused, as in the mockup). An empty email shows the same `Enter a valid email`.
- ASSUMPTION A4: Field errors appear when `Sign in` is tapped, not while typing, as in FEAT-001.
- ASSUMPTION A5: The API base URL comes from configuration and defaults to the documented `https://api.tasknest.example.com/v1`.
- ASSUMPTION A6: The document and mockups say nothing about a 400, a server error, a timeout or no connection on sign-in. All show `Could not sign in. Try again.`, worded after the mockups' `Could not save. Try again.`
- ASSUMPTION A7: `LoginResponse.user` is neither shown nor stored, since no in-scope screen needs it.
- ASSUMPTION A8: `My tasks` shows only its top bar in this feature (no list, no `+`, no pull to refresh).
- ASSUMPTION A9: Back on `My tasks` after sign-in does not return to Login (kept from FEAT-001; TaskNest only states it after logout).
- ASSUMPTION A10: The Hello screen is kept and opened from a second overflow-menu item, `Open greeting`, because FEAT-001's Home button is gone. The mockup's menu shows only `Log out`.
- ASSUMPTION A11: The overflow button's accessible label is `More options`.
- ASSUMPTION A12: No in-scope screen makes an authenticated request yet. AC-019 is proven by sending a request through the app's authenticated client to a stubbed API that answers 401.
- ASSUMPTION A13: A sign-in request times out after 15 seconds.
- Q1 (answered, decision 5): FEAT-001 AC-001 to AC-007, AC-010 and AC-011 conflict with this feature. Should a person retire them in FEAT-001's spec (strike through) before FEAT-002 is implemented? Their checks will otherwise fail `verify`.
- Q2 (answered, decision 6): Is AC-010 right that a successful sign-in opens `My tasks` even though it has no content until the task-list feature ships?
- Q3 (answered, decision 7): Should the 401 message on Login ever use the API's `Error.message` instead of the fixed `Incorrect email or password`?
