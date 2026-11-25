# {{ID}}: {{TITLE}}

Status: Draft
<!-- TODO(prd): delete every TODO(prd) marker once the section below is real. The loop refuses to verify a PRD that still has one. -->

## 1. Objective
TODO(prd): one or two sentences. Who benefits and what changes for them?

## 2. User stories & acceptance criteria
Each criterion is observable and testable, written as `- **AC-001** Given ... When ... Then ...`.
Cover the happy path, validation errors, empty states and boundaries.

- **AC-001** TODO(prd): Given <context>, when <action>, then <observable result>.

## 3. Permissions & roles
TODO(prd): who may do this? Who must be refused, and with which status code?

## 4. Data & validation
TODO(prd): fields, types, lengths, nullability, units.

## 5. Contract impact
TODO(prd): new or changed screens, inputs and stored data. There is no separate API, so say "None" if nothing changes.

## 6. UI & design
TODO(prd): if this feature changes no screen, delete this whole list and write `No UI change.` Otherwise fill in every line.

- **Design source**: TODO(prd): the link to the frame in your design tool, or "none" if there is no design yet and the screen follows the tokens. Put reference images (one per state and size) next to this file, in `design/`.
- **Screens & states**: TODO(prd): each screen, and how it looks and behaves loading, empty, in error and with data.
- **Components**: TODO(prd): the existing components this reuses, and each new one with what it is for.
- **Tokens**: TODO(prd): every colour, space, radius and size comes from `.ai/design/tokens.json`. List any NEW token this needs (it is added there in the same change), or "none".
- **Copy**: TODO(prd): the exact text of headings, buttons, labels, hints and error messages.
- **Responsive & accessibility**: TODO(prd): keyboard and screen-reader behaviour; what is announced when something fails.

## 7. API integration
TODO(prd): if this feature calls no API, delete this whole list and write `No API calls.` Otherwise fill in every line.

- **Operations**: TODO(prd): every operation this feature calls, one per line, in backticks and written the way the documentation writes it (method, space, path), with what it is for and which screen or state calls it. Only documented operations are allowed: `./scripts/sdlc api list` shows them, and the spec fails on any other.
- **Documentation**: TODO(prd): where they are documented: `.ai/api/<name>/` (`./scripts/sdlc api import <file or link>` brings it in).
- **Authentication**: TODO(prd): how a request is authenticated (the scheme the documentation names), where the credential comes from at run time, and what the screen does when it is missing or refused (401, 403).
- **Failure behaviour**: TODO(prd): what the user sees for each documented error response of each operation, for a server error, a timeout and when offline.
- **Data mapping**: TODO(prd): which response fields are shown or stored, how a missing, null or unknown field is handled, and any value the screen converts (dates, money, units).

## 8. Out of scope
TODO(prd): what this feature deliberately does not do.

## 9. Verification map
Filled in `acceptance.json`: every AC above must be covered by at least one check.
