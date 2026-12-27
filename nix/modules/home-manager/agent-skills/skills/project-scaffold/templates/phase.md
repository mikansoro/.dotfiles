# Phase N: Title

**Goal:** One line: what exists when this phase is done
**Status:** PLANNED
**Complexity:** LOW | MEDIUM | HIGH
**Dependencies:** None | Phase X

<!-- milestone-context.sh prints everything above "## Implementation" for every milestone, so keep that part to what
     every milestone needs. It then prints only the milestone's own "#### N.M" and "### Phase N.M" subsections. Keep
     those exact heading forms. -->

## Scope

Implements: PREFIX-NNN (#issue)

## Problem Statement

What the owner cannot do today, and the constraints that shape the work.

## Design Decisions

### Milestone order

**Decision:** The milestones follow PREFIX-NNN one to one. Phase N.1 is PREFIX-NNN M1, and so on.
**Rationale:** Why this order builds on itself.

### A decision

**Decision:** What is settled, concretely: names, signatures, limits, formats.
**Rationale:** Why, citing the proposal, an ADR, research, or a source read on a given date.

### Everything else

**Decision:** Follow PREFIX-NNN, the ADRs it names, and the architecture map in `AGENTS.md`.
**Rationale:** Those documents already settle the rest.

### Planning choices

The proposals, ADRs, research, and `AGENTS.md` do not settle the points below. Each is the simplest option that fits
them. The owner can review and change any of them before the work starts.

- One line per choice: a package location, an error code, a limit, a file layout, a default.

## Milestones

| Milestone | Proposal | Description | Status |
|-----------|----------|-------------|--------|
| N.1 | PREFIX-NNN M1 | Description | NOT STARTED |
| N.2 | PREFIX-NNN M2 | Description | NOT STARTED |

## Implementation

### Files to Modify

1. `path/to/file` (N.1): purpose

### Changes Required

#### N.1 Title

One paragraph of orientation: what this milestone adds and which libraries to look up before calling them.

1. Create `path/to/file`. Show the exported shape in a code block when the exact names matter.
2. The next step, in the order it should be done.
3. The tests: name each one and say what it proves.

#### N.2 Title

1. Steps.

## Acceptance Criteria

### Phase N.1

- [ ] A checkable fact and the test or command that proves it. `TestName` passes.
- [ ] `{{RUN}} {{GATE}}` passes.

### Phase N.2

- [ ] A checkable fact and its proof.
- [ ] `{{RUN}} {{GATE}}` passes.

## Artifact Sync

- After each milestone: tick its criteria, set its status here, and update progress in `docs/phases/index.md`.
- When the phase starts: set this phase to IN PROGRESS and remove it from Pending Phases in the index.
- When the phase completes: set this phase to COMPLETE in this document and the index. The PR that merges the
  phase closes the PREFIX-NNN issue with `Closes #N`, which marks it `implemented`.
