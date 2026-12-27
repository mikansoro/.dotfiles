# UX Audit: {APP_NAME}

| Field | Value |
|-------|-------|
| Date | {DATE} |
| URL | {URL} |
| Commit | {branch and short hash of the build under test, or "unknown" when the source is not local} |
| Profiles | {PROFILES, with viewport and DPR} |
| Evaluators | {LENSES} |
| agent-browser | {VERSION} |
| Coverage | {CAPTURED}/{TOTAL} inventory items; see Coverage |

Emulated touch profiles run Chromium with an iOS or Android viewport, DPR, user agent, and touch flags. They do not
reproduce WebKit rendering. {State whether a real Simulator pass ran.}

## Scores

| Profile | Screens S1-S11 | Mobile M1-M4 | Flows F1-F5 |
|---------|----------------|--------------|-------------|
| desktop | {x.x}/5 | N/A | {x.x}/5 |
| iphone | {x.x}/5 | {x.x}/5 | {x.x}/5 |

### Attribute medians

One row per attribute and one column per profile. Mark capped scores with the cap, as in `2 (cap: overflow)`. Mark
adjudicated spreads with an asterisk.

| Attribute | desktop | iphone |
|-----------|---------|--------|
| S1 Visual hierarchy | | |

## Top findings

The five findings that most improve the experience, ranked by severity and then reach.

1. {Title}. {Severity}. {One sentence of impact.} Fix: {one sentence}. See [F-001](#f-001).

## Desktop versus mobile

Short paragraphs: what works on one profile and not the other, flows that lose capability on phones, and layouts
that are shrunken desktop rather than designed for the phone.

## Findings

### F-001: {Title}

| Field | Value |
|-------|-------|
| Severity | critical, high, medium, or low |
| Attributes | {S3, M2} |
| Profiles | {desktop, iphone} |
| Locations | {every screen or flow step affected} |
| Raised by | {lenses}; {adjudication note if the scores disagreed} |

{What is wrong and who it affects.}

{The convention it breaks.}

Fix: {concrete change}.

![evidence](iphone/expenses-new/empty/viewport.png)

## Per-screen scores

One table per profile. Rows are screen states and columns are attributes. Link each row to its capture directory.

## Flows

One table per flow: steps per profile, F1 to F5 medians, and a link to the step screenshots and video.

## Adjudications

One line per spread of 2 or more: screen, attribute, the scores, the decision, and why.

## Cap overrides

One line per `measure.js` false positive that was not applied as a cap, with the reason.

## Coverage

| Item | desktop | iphone |
|------|---------|--------|
| /route/state | captured | blocked: {reason} |

Routes found in source but not reached by the crawl:

- {route}: {why: orphaned, needs seed data, or behind a role}
