# FEAT-001: Login Page

Status: Accepted

## 1. Objective
Let a user of the mobile app sign in with a username and password, and take them to a Home screen that welcomes them once they are signed in.

## 2. User stories & acceptance criteria
AC-001 to AC-007, AC-010 and AC-011 are retired: FEAT-002 (Email Login and Logout) replaces them. AC-008 and AC-009 stay.
- ~~**AC-001** Given the mobile app has launched, when its first screen shows, then it is the login screen: the heading `Log in`, a `Username` field, a `Password` field, a `Log in` button and a `Forgot password?` link.~~ Retired: replaced by FEAT-002 AC-001.
- ~~**AC-002** Given the login screen is showing, when the user taps `Log in` with the username empty or only spaces, then the screen shows `Enter your username` under the username field and no sign-in is attempted.~~ Retired: replaced by FEAT-002 AC-002 and AC-003.
- ~~**AC-003** Given the login screen is showing, when the user taps `Log in` with the password empty, then the screen shows `Enter your password` under the password field and no sign-in is attempted.~~ Retired: replaced by FEAT-002 AC-005.
- ~~**AC-004** Given the login screen is showing, when the user taps `Log in` with a username longer than 50 characters, then the screen shows `Username must be 50 characters or fewer` and no sign-in is attempted.~~ Retired: replaced by FEAT-002 AC-002 (email replaces username; no 50-character limit).
- ~~**AC-005** Given the login screen is showing, when the user signs in with the username `demo` and the password `demo1234`, then the Home screen shows `Welcome, demo!`.~~ Retired: replaced by FEAT-002 AC-006 and AC-010.
- ~~**AC-006** Given the login screen is showing, when the user signs in with a username and password that are not accepted, then the screen stays on the login screen and shows `Incorrect username or password`.~~ Retired: replaced by FEAT-002 AC-008.
- ~~**AC-007** Given the user has tapped `Log in` with valid input, while the sign-in is in progress, then the button shows a progress indicator instead of its label and tapping it again starts no second sign-in.~~ Retired: replaced by FEAT-002 AC-007.
- **AC-008** Given the login screen is showing, when it first appears, then the password is hidden; when the user taps `Show password` it is shown; when the user then taps `Hide password` it is hidden again.
- **AC-009** Given the login screen is showing, when the user taps `Forgot password?`, then the screen shows the message `Password reset is not available yet.` and stays on the login screen.
- ~~**AC-010** Given the user has signed in and the Home screen is showing, when the user taps `Open greeting`, then the Hello screen from FEAT-000 shows `Hello, World!`.~~ Retired: replaced by FEAT-002 AC-018.
- ~~**AC-011** Given the user has signed in and the Home screen is showing, when the user presses Back, then the app does not return to the login screen.~~ Retired: replaced by FEAT-002 AC-014.

## 3. Permissions & roles
None: the login screen is public. Only the Home screen depends on having signed in, and it is reached only through a successful sign-in.

## 4. Data & validation
- `username`: text. Surrounding spaces are removed before it is checked and used. Required (1 to 50 characters after trimming). ASSUMPTION: the 50-character maximum.
- `password`: text, not trimmed. Required (at least 1 character). Never shown unless the user taps `Show password`, and never stored.
- Validation runs when the user taps `Log in`. ASSUMPTION: errors appear on submit, not while typing.
- Credentials are checked by a local stand-in sign-in that accepts exactly the username `demo` with the password `demo1234` and refuses everything else, after a short delay (about 1 second) so the loading state is visible. No real API exists yet; a later feature replaces the stand-in with the real sign-in service.

## 5. Contract impact
- New screens: Login (now the first screen of the app) and Home.
- Changed: the Hello screen (FEAT-000) is no longer the first screen; it is kept unchanged and opened from Home.
- No stored data and no separate API: sign-in is checked inside the app by the stand-in described in section 4.

## 6. UI & design
- **Design source**: none: there is no design file yet, so both screens follow the default look in `.ai/design/tokens.json`.
- **Screens & states**:
  - Login, idle: heading, `Username` field, `Password` field (hidden, with a show/hide icon button), `Log in` button, `Forgot password?` link.
  - Login, validation error: the message under the field it belongs to; the user stays on the screen.
  - Login, loading: the `Log in` button shows a progress indicator and cannot be tapped; the fields cannot be edited.
  - Login, refused: `Incorrect username or password` shown on the screen; fields keep their values and become editable again.
  - Home, with data: the heading `Welcome, <username>!` and an `Open greeting` button that opens the Hello screen. Home replaces Login, so there is no way back to Login.
- **Components**: reuses the app theme built from the tokens and the existing Hello screen. New: the login form (fields, button, link) and the Home screen.
- **Tokens**: none new. All colours, spacing, radii and type sizes come from `.ai/design/tokens.json`.
- **Copy**:
  - Login heading: `Log in`
  - Field labels: `Username`, `Password`
  - Button: `Log in`
  - Link: `Forgot password?`
  - Show/hide icon button tooltip and label: `Show password` / `Hide password`
  - Errors: `Enter your username`, `Enter your password`, `Username must be 50 characters or fewer`, `Incorrect username or password`
  - Forgot password message: `Password reset is not available yet.` ASSUMPTION: shown as a brief message (snackbar).
  - Home heading: `Welcome, <username>!`
  - Home button: `Open greeting` ASSUMPTION: the button's wording.
- **Responsive & accessibility**: the headings are real headings; each field has a visible label; the show/hide button has the label `Show password` / `Hide password`; error messages are read by the screen reader when they appear; the form scrolls so it stays usable on small screens and with the keyboard open.

## 7. API integration
No API calls.

## 8. Out of scope
- A real sign-in API, sessions, tokens and remembering the user between launches.
- Logging out.
- The password reset flow (only the link and its message are in scope).
- Sign-up, social login, localization.

## 9. Verification map
See `acceptance.json`. Every criterion is proven by a named widget test (`flutter test --plain-name "AC-00x"`), so a name that matches no test fails the check.

## Decisions
1. Credential check: the local stand-in (`demo` / `demo1234`) is used for now.
2. The Hello screen (FEAT-000) is kept and opened from Home. Login replaces it as the first screen.
3. After signing in, Back does not return to the login screen.
