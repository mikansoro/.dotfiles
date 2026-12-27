# Adopting an existing repository

Brings a repository that already has code, design notes, or its own task tracking into this format. The goal is the
same end state as a fresh scaffold: ADRs in `docs/adrs/`, proposals and tickets in forge issues, an AGENTS.md that
agents can follow, and phase documents only while a multi-milestone build is running.

Adoption moves and rewrites the owner's documents. Do it on its own branch, in small commits, and open a PR. Never
mix adoption with feature work.

## 1. Inventory

Read before changing anything. Write the inventory to the PR description draft as you go.

- Agent files: `AGENTS.md`, `CLAUDE.md`, `CLAUDE.local.md`, `.cursorrules`, `CONTRIBUTING.md`. Note every hard
  rule, especially project-specific ones such as rate limits, naming collisions, or data that must never be logged.
- Design documents: `DESIGN.md`, `ARCHITECTURE.md`, `README.md` sections, an old `spec/` or `docs/` tree, ADR-like
  files under any name.
- Work tracking: `TASKS.md`, `TODO.md`, checklists in docs, phase or milestone files, `TODO` comments that describe
  features rather than nits.
- The forge: open issues, existing labels, open PRs, and milestones. `fj issue search --state all` lists issues.
- Conventions already in force: `git log --format='%s' -50` for the commit style, the Makefile or task runner for the
  gate, and the toolchain setup for the command prefix.
- What is built. Skim the code layout so you can tell designed-but-unbuilt from built.

## 2. Ask the owner

Ask the step 1 questions from `SKILL.md`, with defaults taken from the inventory: the prefix, the gate already in the
Makefile, the commit scopes already in `git log`. Add these:

- Which mode the repository runs in after adoption. Maintenance mode has feature branches off the default branch and
  no milestone section in AGENTS.md. Build mode adds the milestone workflow for a phase that is about to start.
  Recommend maintenance mode unless an accepted proposal is ready for a phase.
- For each design document: which parts record decisions (they become ADRs), which describe the current system
  (they stay as operator or architecture docs), and which describe unbuilt work (they become proposals).
- For each task list: whether its open items become tickets, proposals, or are dropped.

Show the owner the mapping as a table before moving anything.

## 3. Map the content

| Found | Becomes |
|-------|---------|
| A recorded decision with its reasons, such as a "why SQLite" section | An ADR in `docs/adrs/` |
| A description of how the system works now | Stays, moved under `docs/` if it is loose at the root |
| A designed but unbuilt feature | A proposal issue, `PREFIX-NNN: Title`, labeled by its real status |
| An open task, bug, or chore | A ticket issue |
| A finished task or phase | Nothing; git history holds it |
| An older `spec/adrs/` or similar | Moved to `docs/adrs/`, numbering kept |
| Older proposal files | Issues; implemented ones are not migrated |
| A phase still in progress | `docs/phases/`, in the layout the scripts parse |

Rules for the rewrite:

- ADRs written from older notes take the date the decision was made, from `git log` of the source file, not today.
  Mark them `accepted`. Write only the reasons the source gives; do not invent rationale. Cite the source file and
  the commit it came from under References.
- Proposal issues keep their original number when they had one, so `BSP-009` stays `BSP-009`. New ones continue
  above the highest existing number.
- Proposal bodies keep the owner's wording. Reformat them into the template's sections without rewriting the content.
- Tickets get one issue each, with a link to the line or section they came from.
- Never delete a source document in the same commit that creates its replacement. Create, check, then delete.

## 4. Change the repository

Commit at each step, with the repository's commit style.

1. Create `docs/adrs/` and the ADRs. Commit.
2. Create the labels listed in `SKILL.md` step 2, after the owner agrees. Create the proposal and ticket issues.
   Record each source item's new issue number in the PR draft.
3. Merge AGENTS.md. Start from `templates/AGENTS.md` and keep every hard rule the repository already had, word for
   word, in the Rules section or a section of its own. In maintenance mode, apply `references/retiring-specs.md`'s
   "Rewrite AGENTS.md" list to the template before filling it. Point "What the project is" at `docs/adrs/` and the
   proposal label. Commit.
4. Create or update `CLAUDE.md` from `templates/CLAUDE.md`. Keep any notes it already had that still apply. Commit.
5. In build mode only, copy the milestone scripts and create `docs/phases/index.md`, plus the phase document for the
   phase about to start. Run `scripts/next-milestone.sh` and `scripts/milestone-context.sh N.1` to prove they parse.
   Commit.
6. Delete the source documents whose content now lives elsewhere: old task lists, old proposal files, an old `spec/`
   tree. Name the parent commit in the body, so the old files are easy to find. Commit.
7. Run the gate. Adoption should change no code, so a failure means something moved that should not have.

## 5. Open the PR

- Title in the repository's commit style, such as `docs: adopt the agent development convention`.
- Bullets: what moved where, the new issue numbers, and the mode chosen.
- List any source content that was dropped, with the reason the owner gave.
- Never close or relabel pre-existing issues in this PR without the owner's say-so.

## Examples of what to expect

- A repository with `docs/DESIGN.md` and `docs/TASKS.md`, where one task is one branch and one PR: the design's
  decision sections become ADRs, the rest of `DESIGN.md` stays as the architecture document, finished tasks are
  dropped, and open tasks become tickets or proposals.
- A repository that finished a build with this skill before the move to issues: `spec/adrs/` moves to `docs/adrs/`,
  unimplemented proposals become issues, and the rest of `spec/` follows `references/retiring-specs.md`.
