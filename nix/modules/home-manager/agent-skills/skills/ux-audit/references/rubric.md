# UX Audit Rubric

Every evaluator scores against this file. Cite a convention when you deduct.

## Scale

| Score | Meaning |
|-------|---------|
| 5 | Follows convention fully. Nothing to fix. |
| 4 | Minor polish issue. A user would not notice. |
| 3 | Noticeable friction. Users succeed but slow down or hesitate. |
| 2 | Real problem. Some users fail, misread, or need a workaround. |
| 1 | Broken or blocking. The attribute fails its purpose. |
| N/A | The attribute does not apply to this screen. Say why. |

Score what the evidence shows. Do not average in hopes about states you did not see.

## Screen attributes

Score these for every captured screen state on every profile.

### S1. Visual hierarchy

The most important content and the primary action win attention first. There is one primary action per view, and it
looks primary through fill, weight, or size. Secondary actions are visibly quieter. Headings step down in size in
the same order as their levels.

Deduct for: competing primary buttons, a primary action that looks secondary, a wall of equal-weight elements, or
decoration that outranks content.

### S2. Layout, alignment, and spacing

Elements sit on a consistent grid. Related items are grouped by proximity, and unrelated ones are separated, per the
Gestalt proximity principle. Spacing uses a consistent scale. Nothing overlaps, clips, or touches the viewport edge
without padding.

Deduct for: ragged left edges, uneven gaps between peers, clipped or overlapping text, and cramped or vast spacing.

### S3. Placement conventions

Elements sit where users expect them, which spares users from learning a new layout (Jakob's law).

- The brand or home link is top-left. Primary navigation is a top bar or left rail on desktop, and a bottom tab bar
  or top menu button on phones.
- Account and settings sit top-right on desktop.
- Form labels sit above fields, or left-aligned beside them on wide screens. Helper text sits under the field.
  Errors sit next to the field they describe.
- Dialog actions sit at the bottom. The primary action and cancel are consistently ordered across the app.
- Destructive actions are separated from routine ones and styled as dangerous.
- Search sits near the top of the content it searches.
- Back or up navigation sits top-left.

### S4. Typography and readability

Body text is at least 16 px on phones and comfortable on desktop. Line length sits near 45 to 75 characters. Line
height is near 1.4 to 1.6 for body text. Contrast meets WCAG 1.4.3: 4.5:1 for normal text and 3:1 for large text.
Typefaces and weights are few and consistent.

### S5. Navigation and wayfinding

The user can tell where they are, how they got there, and how to leave. The current section is marked in the nav.
Page titles match the link that led there. The browser back button behaves. Deep links load the same state.

### S6. Feedback and system status

Every action gets a visible response within about 100 ms. Long work shows progress. Success and failure are
announced near where the user acted. Disabled controls look disabled and say why when it is not obvious. This is
Nielsen's first heuristic, visibility of system status.

### S7. Forms and input

Every field has a visible, persistent label. Placeholder-only labels fail WCAG 3.3.2 in practice, because they vanish
on input. Inputs use the right type, `inputmode`, and `autocomplete` (WCAG 1.3.5). Required fields are marked.
Validation is inline and specific, and it keeps the user's input (WCAG 3.3.1). The app does not ask for the same
information twice in one flow (WCAG 3.3.7).

### S8. Error prevention and recovery

Destructive actions confirm or offer undo. Constraints prevent invalid input before submission. Error messages say
what went wrong and how to fix it in plain language. Empty and 404 states point to a next step.

### S9. Consistency

The same thing looks and behaves the same everywhere: buttons, terms, icons, date and number formats, and dialog
layouts. Compare against the other screens in the inventory, not just this one.

### S10. Accessibility

Use axe results first, then judge what axe cannot: focus is visible (WCAG 2.4.7) and never hidden behind sticky UI
(WCAG 2.4.11). Focus order follows reading order (WCAG 2.4.3). Icon-only buttons have names. Meaning never relies
on color alone (WCAG 1.4.1). Non-text UI such as borders and icons meets 3:1 contrast (WCAG 1.4.11). There is one
`h1`, heading levels are not skipped, and landmarks exist.

### S11. Content and microcopy

Labels and buttons use the user's words, not internal jargon. Buttons say what they do, such as "Save expense"
rather than "Submit". Empty states explain what belongs there and how to add it. Text is free of typos and
placeholder copy.

## Mobile attributes

Score these only on touch profiles, in addition to S1 to S11.

### M1. Touch targets

Targets are at least 44 by 44 px, the size in Apple HIG and WCAG 2.5.5 (AAA). Material uses 48 dp. The hard floor
is 24 by 24 CSS px, or enough spacing, per WCAG 2.2 SC 2.5.8 (AA). Adjacent targets do not crowd each other.

### M2. Thumb reach

Frequent and primary actions sit in the bottom half of the screen or in a bottom bar, within easy reach of a thumb.
Rare or destructive actions may sit at the top. A primary action that is only reachable by scrolling to the end of
a long form needs a sticky footer or a repeated action. Use `targets.byZone` and button `zone` values as evidence.

### M3. Responsive fit

No horizontal page scroll at the device width, and none at 320 px (WCAG 1.4.10). The viewport meta tag is present
and does not block zoom (WCAG 1.4.4). Fixed and sticky elements leave enough room for content. As a guide, they
should cover no more than about 25 percent of the viewport combined. The layout is designed for the phone, not a
shrunken desktop.

### M4. Mobile input ergonomics

Inputs render at 16 px or more, so iOS Safari does not zoom on focus. Numeric and email fields bring up the matching
keyboard through `type` or `inputmode`. `autocomplete` is set for known fields. Primary actions stay reachable when
the keyboard is open. Gestures are never the only way to do something (WCAG 2.5.1).

## Flow attributes

Score these once per flow per profile.

### F1. Efficiency

The task takes the fewest steps that still feel safe. Count the actions and compare them with a reasonable minimum.
Sensible defaults spare the user from typing.

### F2. Clarity of next step

At every step, the next action is obvious without reading instructions. No dead ends.

### F3. Feedback through the flow

Each step confirms that it worked. The final state clearly says the task is done and shows the result.

### F4. Recoverability

The user can back out at any step without losing earlier input. Cancel goes somewhere sensible. Mistakes made
mid-flow can be corrected in place.

### F5. Cross-device parity

The same task is possible on every profile, with comparable steps. A phone may restructure the flow but must not
drop capability.

## Hard caps

Apply these after taking the median. A cap sets the maximum score; it never raises one. Name the cap in the report.

| Evidence | Attribute | Max |
|----------|-----------|-----|
| `horizontalOverflowPx > 0` on the profile | M3, or S2 on desktop | 2 |
| Overflow in the 320 px reflow pass | M3 | 3 |
| No viewport meta tag, or zoom disabled with `user-scalable=no` or `maximum-scale=1` | M3 | 1 |
| Any `targets.below24` entry with `spacingFail: true` | M1 | 2 |
| Any `targets.below24` entry without a spacing failure | M1 | 3 |
| `below44Count` over 25 percent of `targets.total` | M1 | 3 |
| Any `formFields` entry with `iosZoomOnFocus: true` | M4 | 3 |
| Any `formFields` entry with `placeholderOnlyLabel: true` | S7 | 3 |
| axe violation with impact `critical` | S10 | 1 |
| axe violation with impact `serious` | S10 | 2 |
| axe violation with impact `moderate` | S10 | 4 |
| `h1Count` not equal to 1, or `skippedLevels` not empty | S10 | 4 |
| `smallText` entries in body content | S4 | 3 |
| `longLines` entries | S4 | 3 |
| Uncaught page errors in `errors` output on load | S6 | 3 |
| Focus not visible on any stop in the keyboard pass | S10 | 2 |

Check `measure.js` heuristics before applying a cap. A `smallText` hit on a legal footnote, or a `below24` hit on a
visually hidden skip link, is a false positive. Record the override and the reason.

## Severity

| Severity | Definition |
|----------|------------|
| critical | Blocks a core flow, loses data, or locks out a group of users |
| high | A core flow works only with a workaround, or many users will misread the screen |
| medium | Noticeable friction on a common path, or a convention break with a clear fix |
| low | Polish: spacing, wording, or consistency on a rare path |

Rank findings by severity first, then by reach: the number of screens and flows affected.

## Overall scores

Per profile, report the mean of the capped medians for S1 to S11, the mean for M1 to M4 on touch profiles, and the
mean for F1 to F5. Show each mean as a number out of 5 with one decimal. Do not fold them into one number. A single
grade hides where the problems are.
