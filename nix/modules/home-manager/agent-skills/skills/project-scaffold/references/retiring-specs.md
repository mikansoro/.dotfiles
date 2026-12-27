# Retiring the build documents

Once every phase is `COMPLETE`, the phase documents describe history. The code, its tests, and git hold the same
facts more reliably, and stale phase documents start to contradict the code as it changes. Retire them on a branch
of their own.

## Keep

- **ADRs** in `docs/adrs/`. They explain why the code is shaped as it is, and later changes need them.
- **Proposal issues** that are still open. They are the backlog. A later phase picks one up with this skill again.
- **Operator docs** under `docs/`, such as a deploy guide.

Fix links in the ADRs and in open proposal issues. A reference into `docs/phases/` or `docs/research/` becomes plain
text, or points at the commit where the file was deleted.

## Delete

- `docs/phases/`: every milestone is done and its commits record what changed.
- `docs/research/`, unless an ADR depends on a write-up that has no other home. Keep that one.
- `scripts/next-milestone.sh` and `scripts/milestone-context.sh`.

Check that every implemented proposal issue is closed. Close any the phase PRs missed, with a comment naming the PR.

Nothing is lost: the deletion commit's parent still has every file. Name it in the commit body so it is easy to find.

## Rewrite AGENTS.md

Remove:

- "Start here: one milestone per run" and everything that reads `docs/phases/` or runs the milestone scripts.
- Tracking-file rules: phase status words, the phase index, Artifact Sync, and blockers in phase documents.
- Proposal IDs in the architecture map, such as an "Introduced by" column.

Keep, because they still govern changes to the code:

- What the project is, pointing at `docs/adrs/` for decisions and at the `proposal` label for the backlog. Say that a
  proposal must be `accepted` before work on it starts.
- The rules, minus "the specs are the source of truth". The code, its tests, and the ADRs are the source of truth now.
- Looking up APIs, environment, fixing a failing gate, testing, committing, review, and the architecture map,
  conventions, and approved dependencies.
- Stop conditions, with blockers reported to the owner instead of written into a phase document.
- The branch rule, pointed at feature branches off the default branch instead of the build branch. Tickets and
  proposals are closed by the PR that resolves them, with `Closes #N` in its body.

Update `CLAUDE.md` to match: drop the per-milestone reviewer note, or tie the reviewer to finished changes instead.

## Starting new work later

A new feature restarts the convention: accept a proposal issue, recreate `docs/phases/` and the milestone scripts with
this skill, write its phase, and restore the milestone section of AGENTS.md for the duration.
