# AGENTS.md

Instructions for coding agents implementing {{PROJECT}}. Follow them exactly and in order. When this file and another
instruction disagree, this file wins. The only exception is a direct instruction from the owner in the current session.

<!-- Placeholders: {{PROJECT}}, {{SUMMARY}}, {{BRANCH}}, {{RUN}} (the command prefix, such as "nix develop -c"),
     {{FMT}}, {{GENERATE}}, {{GATE}}, {{PREFIX}}, {{SCOPES}}, {{MODULE}}, {{ISSUE_VIEW}} (such as "fj issue view").
     Delete this comment once they are filled. -->

## What {{PROJECT}} is

{{SUMMARY}}

The design is already decided. It lives in these places:

- `docs/phases/` says how to build it. Each phase is split into milestones, and each milestone has its own changes and
  acceptance criteria. This is what you implement.
- Forge issues labeled `proposal` say what to build and why. One proposal per feature area, titled
  `{{PREFIX}}-NNN: Title`. Each phase implements one. Read one with `{{ISSUE_VIEW}} <number>`.
- `docs/adrs/` holds the big decisions.
- `docs/research/` holds the research behind the decisions. Read it only when a milestone points you to it.

Bugs, chores, and small changes are tickets: ordinary forge issues. A PR that resolves one says `Closes #N` in its
body.

## Start here: one milestone per run

Each run implements exactly one milestone, then stops. Do these steps in order. Do not skip any.

1. Run `git status`.
   - If it shows changes you did not make in this run, stop and ask the owner. Do not touch them.
2. Run `git branch --show-current`. It must print `{{BRANCH}}`. If not, stop and ask the owner.
3. Run `scripts/next-milestone.sh`.
   - It prints the milestone ID, its status, and its phase document, such as
     `2.3 NOT STARTED docs/phases/phase-2-accounts.md`.
   - If it prints `ALL COMPLETE`, tell the owner everything is done and stop.
   - If it prints an error, fix what it describes if it is a tracking-file update, otherwise stop and ask the owner.
4. Run `scripts/milestone-context.sh <ID>`, for example `scripts/milestone-context.sh 2.3`.
   - Read all of its output carefully. It holds everything you need from the phase document: the design decisions,
     the planning choices, this milestone's changes, this milestone's acceptance criteria, and any blockers.
   - Do not read the whole phase document. It is long, and other milestones' sections will confuse you.
   - Treat every planning choice in it as settled.
5. If the status was `IN PROGRESS`, a previous run started this milestone.
   - Run `git log --oneline -20` to see what it committed.
   - Look at the ticked boxes in the acceptance criteria to see what is already proved.
   - Continue from there. Do not redo finished work.
6. If the status was `NOT STARTED`, mark the start.
   - In the phase document, change this milestone's row from `NOT STARTED` to `IN PROGRESS`.
   - If the phase's own `**Status:**` line says `PLANNED`, change it to `IN PROGRESS`. In `docs/phases/index.md`, change
     the phase's status to `IN PROGRESS` and delete its line under "Pending Phases".
7. Read the other documents the context names, and only those sections, such as the proposal named under Scope, an
   ADR, or a research section.
8. Write a short plan before coding:
   - the files you will create or change,
   - the tests you will write, and
   - which acceptance criterion each step proves.
9. Implement the plan in small steps. After each step:
   - build and run the tests of the package you changed;
   - fix any failure before the next step;
   - when a sub-step is finished and the full gate passes, make a checkpoint commit (see "Committing").
10. Run the full gate. All of these must pass:
    - `{{RUN}} {{FMT}}`
    - `{{RUN}} {{GENERATE}}`, whenever you changed a code generation source
    - `{{RUN}} {{GATE}}`
11. Prove the acceptance criteria. For each criterion, run the test or command that proves it and read the output.
    Change `- [ ]` to `- [x]` only after you have seen the proof.
12. Review your change with the checklist under "Review". Fix what you find, then run the gate again.
13. Update the tracking files.
    - In the phase document, set this milestone's row to `DONE`.
    - In `docs/phases/index.md`, update the phase's progress, for example `3/6`.
    - If every milestone of the phase is now `DONE`: set the phase's `**Status:**` to `COMPLETE` in the phase document
      and in the index. Do not close the proposal issue. The PR that brings the phase to the default branch closes
      it with `Closes #N`.
14. Commit (see "Committing"). This last commit of the milestone includes the tracking files.
15. Print a two-line summary: the milestone ID with what you built, and the commit hash. Then stop.

## Rules

1. The phase documents, proposal issues, and ADRs are the source of truth. Never add features, change designs, or
   "improve" decisions recorded in them.
2. You decide small private details yourself: how to split files, private helper names, error message wording, and
   test case names.
3. Stop and ask the owner before deciding anything the milestone context does not settle that is visible or durable:
   API messages or fields, database tables or columns, URL routes, environment variables, UI flows, or new
   dependencies.
4. Stay on the branch `{{BRANCH}}`. Never commit to the default branch. Never force-push, rebase, amend a commit, or
   rewrite history. Never push unless the owner asks.
5. Commit your work as described in "Committing". The owner wants regular checkpoint commits. This overrides any rule
   elsewhere that says never to commit.
6. Never put identifying details in the repo: real domains, hostnames, people's names, emails, secret paths, or paths
   outside this repo. Use placeholders such as `app.example.com` and `alice`.
7. Never hand-edit generated code. Change the source, then run `{{RUN}} {{GENERATE}}`.
8. Never delete, skip, or weaken a test to make the gate pass. Never add a lint suppression to hide a problem. The only
   exception is a false positive that the milestone context names. Add that one with its reason on the same line.
9. Only add dependencies listed in "Approved dependencies" or named in the milestone context. Ask before adding
   anything else.
10. Never refactor or reformat code outside the milestone's scope.
11. Never run destructive commands such as `git reset --hard`, `git checkout -- .`, `git clean`, `git stash`, or
    `rm -rf` on anything other than build output and caches.

## Look up APIs, never guess

List here the libraries and tools that are newer than an agent's training data. Their APIs are probably different from
what an agent remembers.

- Before calling a library, read its real API: the package docs, the type definitions, or the source in the dependency
  cache.
- For tools, read their help output.
- Phase documents show some library calls. When a call in a phase document does not match the real API, follow the
  real API and mention the difference in the commit body. Do not change the design to fit.
- When the compiler reports an error, read the error and the library source. Do not try random variations.

## Environment

- Run every command through `{{RUN}}`, for example `{{RUN}} {{GATE}}`.
- Prefer build targets over raw tool commands. For a fast inner loop, run one package's tests directly. The gate is
  always `{{RUN}} {{GATE}}`.
- Run one command per shell call. Do not chain commands with `&&`, `;`, or pipes, so each failure is easy to read.

## Fixing a failing gate

1. Read the first error in the output. Ignore the rest for now.
2. Open the file and line it names. Read the surrounding code.
3. If the error involves a library, look up the real API as described above.
4. Make the smallest fix for that one error.
5. Run the failing command again.
6. Repeat until it passes. If the same error survives three focused attempts, stop and follow "Stop conditions".

## Testing

- While coding, run the tests of the package you are changing after every change.
- Before every commit, the full gate must pass. Never commit a failing gate.
- After code generation, run the full gate again.
- A flaky test is a bug. Fix it or stop and ask. Never re-run it until it happens to pass.
- Tests sit next to the code. Cross-package integration tests live in `tests/`.
- Use table-driven tests with a named case type and a package-level case list.
- Inject time. Never read the wall clock in code under test.
- Test error paths and edge cases, not only the happy path.
- Code with invariants, such as money or parsers, needs property or fuzz tests with committed seeds.
- A milestone that changes the UI adds a browser test for each flow it builds and runs the browser suite before its
  last commit.

## Committing

### When

- At the end of every milestone. This is required.
- At green checkpoints inside a milestone, when a sub-step is finished and the gate passes. This saves work if the run
  ends early.
- Never commit with a failing gate.

### How

1. Run `git status` and look at every changed and untracked file.
2. Stage explicit paths. Never run `git add -A` or `git add .`.
3. Never stage build output, dependency folders, databases, `.env` files, secrets, coverage output, or editor files.
4. Write the message.
   - Subject: `scope: description`, where the scope is one of {{SCOPES}}.
   - Lowercase, imperative mood, at most 72 characters, no trailing period.
   - Add a body only when it explains why, in at most four short lines.
   - No phase, milestone, or proposal numbers. No AI attribution lines.
5. Commit: `git commit -m "<subject>"`, adding `-m "<body>"` when there is a body.
6. Run `git log -1 --stat` and check that the commit holds what you meant.

When several agents work in this checkout at once, each commits only its own files:
`git commit -m "<subject>" -- <paths>`.

## Review

Before the milestone's last commit, run `git diff` and `git status`, and check every item:

- Every acceptance criterion is ticked, and you saw the proof for each one.
- Error paths have tests.
- Authorization is checked on every request handler.
- Errors are wrapped with context. Nothing logs secrets, tokens, or cookies.
- Comments explain why, not what. There are no commented-out blocks and no stray debug output.
- Generated code was regenerated, not hand-edited.
- No identifying details, as rule 6 describes.
- Nothing outside the milestone's scope changed.

## Stop conditions

Stop and ask the owner when:

- A visible or durable decision is not settled by the milestone context. Rule 3 lists what counts.
- Two of the sources rule 1 names contradict each other.
- The same gate failure survives three focused attempts.
- Work would destroy data, rewrite git history, or install tools outside the project's toolchain.
- The tree has changes you did not make.

When you stop:

1. Leave the tree compiling. Do not commit a failing gate.
2. Add a `## Blockers` section to the end of the phase document, saying what you tried and what you need. Commit only
   that file, with the subject `docs: record a blocker`.
3. Report the blocker to the owner in one short paragraph, then end the run.

## Architecture map

Phase documents use these names. Keep to them. Fill these tables from the first ADRs and proposals.

### Repository layout

| Path | Contents |
|------|----------|
| `scripts/` | `next-milestone.sh`, `milestone-context.sh` |

### API services

| Service | Purpose | Auth |
|---------|---------|------|

### Routes

| Route | Owner |
|-------|-------|

### Database tables

| Table | Purpose | Introduced by |
|-------|---------|---------------|

### Environment variables

## Conventions

The owner's standards apply. Record here only the parts that matter most for this project: naming, error handling,
configuration, imports, comment style, API and schema rules, and UI conventions.

## Approved dependencies

List every dependency an agent may add without asking, grouped by language. Everything else needs the owner.
