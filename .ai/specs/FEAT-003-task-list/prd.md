# FEAT-003: Task List

Status: Accepted (generated from scaffold_requirements.pdf; reviewed 2026-12-02: all assumptions accepted as drafted)

## 1. Objective
Fill the `My tasks` screen from FEAT-002 with the signed-in user's tasks from the TaskNest API: newest first, 20 at a time with more loaded on scroll, filtered by All, Open or Done, refreshed by pulling down, and marked done or reopened with a checkbox. Every state the mockups show (loading, content, empty, filtered empty, load error, loading more, update failed) is covered.

## 2. User stories & acceptance criteria
### Loading and showing tasks (Source: §4 Task list; mockups p.2)
- **AC-001** Given the user is signed in, when `My tasks` opens and the first page of tasks has not arrived yet, then a loading state shows (labelled `Loading tasks` for the screen reader) and neither task rows nor `No tasks yet` show. (Source: §4 AC-06; mockups p.2 "Loading")
- **AC-002** Given the user is signed in, when `My tasks` opens with the `All` filter, then one request for the first page is sent with `page` 1, `limit` 20 and no `status`, carrying the stored token. (Source: §4 "20 per page"; ASSUMPTION A4)
- **AC-003** Given the API returns tasks, when the list shows, then each row shows the task's title, `Due 5 Dec 2026` for a due date of 2026-12-05 or `No due date` when it has none, and a checkbox that is ticked for a `done` task and not ticked for an `open` one; the rows are in the order the API returned them. (Source: §4 "Newest first", "Each row shows title, due date if set, and a done checkbox"; mockups p.2 "Content"; ASSUMPTIONS A3, A5)
- **AC-004** Given the user has no tasks, when `My tasks` loads with the `All` filter, then `No tasks yet`, `Add your first one.` and an `Add task` button show. (Source: §4 AC-07; mockups p.2 "Empty")
- **AC-005** Given the list or its empty state is showing, when the user taps `Add task` or the `+` button, then the message `Adding tasks is not available yet.` shows and `My tasks` stays open. (Source: mockups p.2; ASSUMPTION A2)

### Load errors (Source: §4 AC-08; mockups p.3 "Load error")
- **AC-006** Given the user is signed in, when loading the first page fails with a server error, a timeout, no connection or a response that is not a valid task page, then `Could not load tasks`, `Check your connection and try again.` and a `Retry` button show. (Source: §4 AC-08; mockups p.3; ASSUMPTION A7)
- **AC-007** Given the load error is showing, when the user taps `Retry` and the API now returns tasks, then the loading state shows again and then the tasks show. (Source: §4 AC-08)

### Filters (Source: §4 "Filters: All, Open, Done"; mockups p.2, p.3)
- **AC-008** Given the list is showing, when the user taps `Open`, then the first page is requested with `status` `open` and only open tasks show. (Source: §4 AC-09)
- **AC-009** Given the list is showing, when the user taps `Done`, then the first page is requested with `status` `done` and only done tasks show. (Source: §4 AC-09)
- **AC-010** Given the `Open` or `Done` filter is selected, when the API returns no tasks, then `No open tasks` or `No done tasks` shows, and no `Add task` button. (Source: mockups p.3 "Filtered empty"; ASSUMPTION A12)
- **AC-011** Given the `Open` or `Done` filter is selected, when the user taps `All`, then the first page is requested again without `status` and every task shows. (Source: §4 "Filters: All, Open, Done")

### Marking done and reopening (Source: §4 AC-10; mockups p.3 "update failed")
- **AC-012** Given an open task is listed, when the user taps its checkbox, then the checkbox is ticked at once and one update request is sent for that task with `status` `done`; when the API accepts it the checkbox stays ticked. (Source: §4 AC-10; ASSUMPTION A10)
- **AC-013** Given a done task is listed, when the user taps its checkbox, then the checkbox is cleared at once and one update request is sent for that task with `status` `open`; when the API accepts it the checkbox stays cleared. (Source: §4 AC-10, §2 "mark done or reopen")
- **AC-014** Given the user tapped a task's checkbox, when the update fails with 400, 404, a server error, a timeout or no connection, then the checkbox returns to its previous state and the snackbar `Could not update task` shows. (Source: §4 AC-10; mockups p.3)
- **AC-015** Given the `Open` or `Done` filter is selected, when a task's status update succeeds, then that task leaves the list. (Source: §4 AC-09; ASSUMPTION A11)

### Paging (Source: §4 "20 per page, loading more on scroll"; mockups p.3 "Loading next page")
- **AC-016** Given the user has 45 tasks, when they scroll to the end of the list, then `Loading more...` shows while page 2 is requested; scrolling to the end again requests page 3; after it all 45 tasks are listed and scrolling to the end sends no further request. (Source: §4 AC-11; mockups p.3)
- **AC-017** Given more tasks exist than are listed, when loading the next page fails, then the tasks already listed stay, the snackbar `Could not load more tasks` shows, and scrolling to the end again requests the same page. (Source: §4 AC-11; ASSUMPTION A8)

### Pull to refresh (Source: §4 "Pull to refresh"; mockups p.2)
- **AC-018** Given the list is showing, when the user pulls it down, then the first page is requested again with the selected filter and the list shows the new result. (Source: §4 "Pull to refresh")
- **AC-019** Given the list is showing, when a refresh fails, then the tasks already listed stay and the snackbar `Could not load tasks` shows. (Source: §4; ASSUMPTION A9)

### Session expired (Source: §7 Non-functional)
- **AC-020** Given the user is signed in, when loading tasks or updating a task is answered 401, then Login opens and shows `Session expired`, and after a restart the app opens on Login. (Source: §7 "Any 401 after login removes the token and opens Login with 'Session expired'")

### Non-functional (Source: §7 Non-functional)
- **AC-021** Given `My tasks` shows its list, its empty state or its load error, when its controls are measured, then every tappable control (`All`, `Open`, `Done`, each checkbox, `+`, `Add task`, `Retry`) is at least 48 x 48 dp. (Source: §7 "Touch targets are at least 48 dp")
- **AC-022** Given the system text size is set to 200%, when `My tasks` shows its list, its empty state or its load error, then the text is drawn at the larger size, no layout overflows, and every control can be scrolled to and used. (Source: §7 "Text follows system font scaling")
- **AC-023** Given the user loads tasks, changes a task's status and refreshes, when everything the app wrote to its log during those steps is collected, then it does not contain the token. (Source: §7 "The token and password are never logged")

## 3. Permissions & roles
- `My tasks` is reachable only with a stored token (FEAT-002). Every request in this feature carries `Authorization: Bearer <token>` through FEAT-002's authenticated client; a 401 ends the session (AC-020).
- The API returns only the signed-in user's tasks; the app does no filtering by user.

## 4. Data & validation
- Task fields shown, from `Task`: `title` (text, shown as is), `dueDate` (optional `date`, shown as `Due d MMM yyyy`, for example `Due 5 Dec 2026`; absent shows `No due date`), `status` (`open` or `done`, drives the checkbox). `id` identifies the task in updates. `description` and `createdAt` are not shown.
- Paging, from `TaskPage`: `items`, `page`, `limit`, `total`. The app asks for `limit` 20 and pages 1, 2, 3, ... and stops when it has listed `total` tasks or a page comes back empty (ASSUMPTION A6).
- The user enters no data in this feature. The only change it sends is a task's `status`.

## 5. Contract impact
- Calls `GET /tasks` and `PATCH /tasks/{taskId}` for the first time, through FEAT-002's authenticated client, so FEAT-002's "any 401 after login" rule now applies to real requests.
- Changed screen: `My tasks` gets a body (filters, list, `+` button and every state). Its top bar and overflow menu (`Log out`, `Open greeting`) stay as FEAT-002 built them.
- FEAT-002 ASSUMPTION A8 (`My tasks` shows only its top bar) and A12 (no screen makes an authenticated request yet) no longer hold after this feature. Their criteria still pass: no FEAT-002 criterion asserts an empty body. FEAT-002's tests may need their stubbed API to answer `GET /tasks` (an implementation matter, not a spec change).
- No new dependency is expected.

## 6. UI & design
- **Design source**: `design/scaffold_mockups.pdf` (from `scaffold_mockups.pdf`): p.2 "Task list: main states" (Content, Loading, Empty), p.3 "Task list: other states" (Load error, Loading next page + update failed, Filtered empty).
- **Screens & states** (all on `My tasks`, below the FEAT-002 top bar):
  - Filters: a row of three buttons `All`, `Open`, `Done`, the selected one filled, the others outlined. `All` is selected when the screen opens.
  - Loading (p.2): grey placeholder rows in place of the list.
  - Content (p.2): one card per task: checkbox on the left, title, and under it `Due 5 Dec 2026` or `No due date` in smaller secondary text. A done task's title is dimmed (ASSUMPTION A17). A round `+` button floats bottom right.
  - Empty (p.2): centred `No tasks yet` (heading), `Add your first one.` and a full-width `Add task` button.
  - Load error (p.3): centred `Could not load tasks` (heading), `Check your connection and try again.` and a full-width `Retry` button.
  - Loading next page (p.3): `Loading more...` under the last row.
  - Update failed (p.3): snackbar `Could not update task`.
  - Filtered empty (p.3): centred `No done tasks` (or `No open tasks`), with the `+` button.
- **Components**: reuses the FEAT-002 `My tasks` top bar and overflow menu, the app theme built from the tokens, and its filled and outlined buttons. New: the filter row, the task row, the placeholder rows and the centred message states.
- **Tokens**: none new. The mockups' primary `#3F51B5` is drawn with the existing accent token, as decided for FEAT-002 (decision 3 there); the placeholder grey uses an existing neutral token. `.ai/design/tokens.json` is not changed.
- **Copy**:
  - Filters: `All`, `Open`, `Done`
  - Due date: `Due 5 Dec 2026` (format `Due d MMM yyyy`); none: `No due date`
  - Empty: `No tasks yet`, `Add your first one.`, button `Add task`
  - Filtered empty: `No open tasks`, `No done tasks`
  - Load error: `Could not load tasks`, `Check your connection and try again.`, button `Retry`
  - Loading more: `Loading more...`
  - Snackbars: `Could not update task`, `Could not load more tasks` (ASSUMPTION A8), `Could not load tasks` (refresh failed, ASSUMPTION A9), `Adding tasks is not available yet.` (ASSUMPTION A2)
  - Accessible labels: loading state `Loading tasks` (ASSUMPTION A14); `+` button `Add task` (ASSUMPTION A18); each checkbox is labelled with its task's title.
- **Responsive & accessibility**: portrait phones (§2). Touch targets at least 48 dp (AC-021). Text follows the system font size; rows grow with the text and every state scrolls (AC-022). Headings: `My tasks`, `No tasks yet`, `Could not load tasks`. Snackbars are announced. Done is shown by the ticked checkbox, never by colour alone.

## 7. API integration
- **Operations**:
  - `GET /tasks`: lists the user's tasks. Called when `My tasks` opens, on a filter change, on `Retry`, on pull to refresh, and for each next page on scroll (AC-001 to AC-011, AC-016 to AC-019). Query: `page`, `limit` 20, and `status` `open` or `done` for those filters (none for `All`).
  - `PATCH /tasks/{taskId}`: marks a task done or reopens it. Called when a checkbox is tapped (AC-012 to AC-015). Body `TaskUpdate` with only `status`.
- **Documentation**: `tasknest-api` (`.ai/api/tasknest-api/openapi.yaml`, OpenAPI 3.0.3, "TaskNest API" 1.0.0).
- **Authentication**: `bearerAuth` (HTTP bearer, JWT), sent by FEAT-002's authenticated client. A 401 on either operation removes the token and opens Login with `Session expired` (AC-020). The documentation defines no 403.
- **Failure behaviour**:
  - `GET /tasks`, first page: 500, any other unexpected status, timeout, no connection, or a body that is not a valid `TaskPage`: the load error state (AC-006). 401: session expired (AC-020).
  - `GET /tasks`, next page: the same failures: snackbar `Could not load more tasks`, rows kept (AC-017).
  - `GET /tasks`, refresh: the same failures: snackbar `Could not load tasks`, rows kept (AC-019).
  - `PATCH /tasks/{taskId}`: 400, 404, 500, any other unexpected status, timeout, no connection: checkbox reverts, snackbar `Could not update task` (AC-014). 401: session expired (AC-020). The API's `Error.message` is never shown.
  - Requests time out after 15 seconds, as sign-in does (ASSUMPTION A15).
- **Data mapping**: `TaskPage.items[]` become rows in the order received; `TaskPage.total` decides whether more pages exist. From each `Task`: `id`, `title`, `status` are required (a task missing one, or with a `status` other than `open` or `done`, makes the page invalid: ASSUMPTION A19); `dueDate` is optional (absent or null shows `No due date`); `description` and `createdAt` are read but not shown. The `Task` returned by a successful `PATCH` replaces the row's data.

## 8. Out of scope
- Creating a task (§5): the `+` and `Add task` buttons only show a message in this feature (ASSUMPTION A2).
- Task detail, edit and delete (§6): tapping a row does nothing yet (ASSUMPTION A16).
- Offline mode and caching (§2 "Out of scope"): nothing is kept between launches.
- Not machine-verifiable here: that the API itself orders tasks newest first (§4 "Newest first"). The app shows them in the order received (AC-003); the order is the server's.
- Landscape and tablets (§2).

## 9. Verification map
See `acceptance.json`. Every criterion is proven by a named Flutter test in a new file, `test/ui/task_list_page_test.dart` (`flutter test <file> --plain-name "AC-0xx"`), run against a stubbed TaskNest API that records each request, so a name that matches no test fails the check.

## Decisions
1. Every ASSUMPTION (A1 to A19) is accepted as written.
2. Q1 answered: until create (§5) ships, `Add task` and `+` show `Adding tasks is not available yet.`
3. Q2 answered: under `Open` or `Done`, a task leaves the list as soon as its status change succeeds.
4. Q3 answered: a failed next page or refresh shows a snackbar.

## Assumptions & open questions
- ASSUMPTION A1: The scope is §4 Task list and the §7 rules as they apply to it. Create (§5), detail, edit and delete (§6) are separate features.
- ASSUMPTION A2: The mockups show `Add task` and `+` but creating a task is §5. Until that feature ships, both show `Adding tasks is not available yet.` (worded like FEAT-002's `Password reset is not available yet.`).
- ASSUMPTION A3: A due date shows as `Due d MMM yyyy` in English (`Due 5 Dec 2026`, as in the mockups), taken as a calendar date with no time-zone change.
- ASSUMPTION A4: `All` sends no `status`. Changing the filter shows the loading state and loads page 1 for that filter. The selected filter is not remembered between launches.
- ASSUMPTION A5: The app keeps the order the API returns (documented as newest first) and does not sort.
- ASSUMPTION A6: The next page is requested when the user scrolls to the end of the list, and only while fewer than `total` tasks are listed and the last page was not empty.
- ASSUMPTION A7: The mockup's load-error copy is used for every first-page failure except 401: server error, timeout, no connection and an invalid body.
- ASSUMPTION A8: When a next page fails, the listed tasks stay, the snackbar `Could not load more tasks` shows, and scrolling to the end again retries that page.
- ASSUMPTION A9: When a pull-to-refresh fails, the listed tasks stay and the snackbar `Could not load tasks` shows.
- ASSUMPTION A10: The checkbox changes at once (before the API answers), the request body holds only `status`, and that checkbox cannot be tapped again until the API answers.
- ASSUMPTION A11: Under `Open` or `Done`, a task whose status change succeeds leaves the list, because it no longer matches the filter.
- ASSUMPTION A12: The filtered-empty copy for `Open` is `No open tasks` (the mockup shows only `No done tasks`), and filtered-empty has no `Add task` button, as in the mockup.
- ASSUMPTION A13: Pull to refresh works on the list, the empty state and the filtered-empty state; the load error uses `Retry`.
- ASSUMPTION A14: The loading state's accessible label is `Loading tasks`.
- ASSUMPTION A15: Task requests time out after 15 seconds, as sign-in does (FEAT-002 A13).
- ASSUMPTION A16: Tapping a row (outside its checkbox) does nothing until the task-detail feature ships.
- ASSUMPTION A17: A done task's title is dimmed, as in the mockup; done is also shown by the ticked checkbox.
- ASSUMPTION A18: The `+` button's accessible label is `Add task`.
- ASSUMPTION A19: A task without `id`, `title` or a valid `status` makes its whole page invalid (handled as a load failure), rather than being skipped.
- Q1 (answered, decision 2): Until create (§5) ships, should `Add task` and `+` show `Adding tasks is not available yet.` (A2), or be hidden?
- Q2 (answered, decision 3): Under `Open` or `Done`, should a task leave the list as soon as its status change succeeds (A11), or stay until the next refresh?
- Q3 (answered, decision 4): Should a failed next page or refresh show a snackbar (A8, A9), or an inline message with its own `Retry`?
