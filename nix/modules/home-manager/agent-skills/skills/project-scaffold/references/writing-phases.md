# Writing phases an agent can execute cold

A milestone is read by an agent with no memory of earlier runs. It sees only what `milestone-context.sh` prints: the
phase header, the design decisions, the planning choices, the milestone table, its own changes, its own acceptance
criteria, and any blockers. Write for that reader.

## Before writing

- The proposal must be `accepted`. Every open question in it is settled or deferred to a named milestone.
- Read the ADRs and research the proposal cites. Copy the facts a milestone needs into the phase; do not make the agent
  chase links for core facts.
- Read the real APIs of the libraries the phase uses, at the versions pinned in the repo. Record what you checked and
  when, such as "The `DecodeExif` comment says ... (read 2026-11-25)". Agents trust these notes over their memory.

## Design decisions versus planning choices

- A **design decision** is settled by the proposal, an ADR, or research. Write it as `**Decision:**` plus
  `**Rationale:**` and cite the source.
- A **planning choice** is something none of those settle but the work needs: a package name, an error code, a file
  layout, a default limit. Pick the simplest option that fits, list it under "Planning choices", and let the owner
  review the list before the phase starts. Agents treat planning choices as settled. That is what stops them from
  inventing durable details mid-run.
- When the owner later changes a decision, edit it in place and add a dated note, such as "Superseded on 2026-12-06:
  ...". Keep the old reasoning visible.

## Sizing milestones

- One milestone is one reviewable unit, roughly a day of focused work and one coherent commit series.
- Order milestones so each builds on finished, tested work: storage, then logic, then the API, then the UI.
- A phase of three to six milestones is typical. Split a proposal across phases rather than writing a phase of twelve.
- Keep UI milestones separate from backend ones. They need a browser test pass and a different review.

## Writing Changes Required

- Start each `#### N.M Title` with a short orientation paragraph: what it adds, which packages it touches, which APIs
  to look up first.
- Number the steps in the order they should be done. Each step names the file it creates or changes.
- Show exact code when names, signatures, schemas, or messages matter. Leave bodies to the agent when only behavior
  matters, and describe the behavior precisely.
- Name every test and say what it proves. Property and fuzz tests name their invariant and their seed corpus.
- Say what not to do when the obvious approach is wrong, and why.
- Point at existing code to copy for shape, such as "Copy the shape of `NewExpensePending`".

## Writing acceptance criteria

- Each criterion is a checkable fact plus its proof: a test name, a command and its expected output, or a file and the
  line it must contain.
- Avoid judgments that cannot be shown, such as "the code is clean".
- End every milestone with the gate passing.
- UI milestones add "the browser suite passes" and name the browser test for each flow.

## Keeping the scripts working

- The milestone table rows are `| N.M | PREFIX-NNN Mx | description | STATUS |`, with status `NOT STARTED`,
  `IN PROGRESS`, or `DONE`.
- Changes live under `## Implementation`, then `### Changes Required`, then `#### N.M Title`.
- Criteria live under `## Acceptance Criteria`, then `### Phase N.M`.
- Put fenced code anywhere; the context script passes fences through untouched.
- Run `scripts/milestone-context.sh N.M` for each milestone after writing. It exits non-zero with a warning when a
  heading is missing.

## Blockers

When a run stops, it appends `## Blockers` to the phase document with what it tried and what it needs. The owner
answers in the same section, or changes the decisions and planning choices it points at. The context script prints
the section on the next run. Delete answered blockers once the milestone is done.
