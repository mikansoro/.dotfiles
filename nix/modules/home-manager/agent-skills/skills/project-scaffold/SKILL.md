---
name: project-scaffold
description: Set up a repository for milestone-driven development by coding agents, or adopt an existing repository into the same format. Keeps ADRs in docs/adrs/, proposals and tickets in forge issues, and phase documents in docs/phases/ while a build runs. Adds the next-milestone and milestone-context scripts and an AGENTS.md that runs one milestone per agent run with a test gate, checkpoint commits, review, and blocker handling. Also covers writing phase documents an agent can execute cold, and retiring the build documents when the work is done. Use when starting a project that agents will build, when asked to "scaffold a project", "set up milestones", "set up phases and proposals", "make this repo agent-driven", or "adopt this repo" into the convention.
---

# Project scaffold

Sets up a repository so coding agents can build it one milestone at a time, from a written design, without losing
the thread between runs. The convention comes from a project that agents built end to end across nine phases and
forty milestones.

The method in one paragraph: the design is decided up front and written down. Proposals, kept as forge issues, say
what to build and why. Phases say how, split into milestones. Each milestone carries its own changes and acceptance
criteria. An agent run picks the next milestone with a script, reads only that milestone's slice of the phase
document with a second script, implements it, proves every criterion, passes the gate, updates the tracking files,
commits, and stops. Anything the documents do not settle stops the run and goes to the owner.

## Where things live

| What | Where | Lifetime |
|------|-------|----------|
| ADRs | `docs/adrs/ADR-NN-slug.md` | Permanent. Superseded, never deleted |
| Proposals | Forge issues labeled `proposal`, titled `PREFIX-NNN: Title` | Closed by the PR that implements them |
| Tickets: bugs, chores, small changes | Forge issues | Closed by the PR that fixes them |
| Phases | `docs/phases/phase-N-slug.md` and `docs/phases/index.md` | Deleted when the build is retired |
| Research write-ups | `docs/research/` | Deleted when the build is retired, unless an ADR rests on one |
| Operator docs | `docs/`, such as `docs/deploy.md` | Permanent |

There is no `spec/` tree. Proposals and tickets never live as files in the repository. The issue tracker is their
index, and `fj issue search --labels proposal` (or `gh issue list --label proposal`) lists them.

### Proposal status

A proposal's status is its labels and its open or closed state. The words match the owner's proposal lifecycle.

| Status | Issue state |
|--------|-------------|
| `draft` | Open, labeled `proposal` only |
| `designing` | Open, `proposal` and `designing` |
| `accepted` | Open, `proposal` and `accepted` |
| `scheduled` | Open, `proposal` and `scheduled`; its phase document exists |
| `implemented` | Closed by the merged PR that finished it, with `Closes #N` in the PR body |
| `deferred` | Open, `proposal` and `deferred` |
| `rejected`, `superseded`, `retracted` | Closed with that label, and a comment saying why or naming the replacement |

Keep exactly one status label on a proposal. The issue body uses `templates/proposal.md`, minus the status line.

## Files in this skill

| Path | Use |
|------|-----|
| `scripts/next-milestone.sh` | Prints the next milestone ID, its status, and its phase document |
| `scripts/milestone-context.sh` | Prints one milestone's slice of its phase document |
| `templates/AGENTS.md` | The agent workflow: start steps, rules, testing, committing, review, stop conditions |
| `templates/CLAUDE.md` | Claude Code notes that point at AGENTS.md |
| `templates/phase.md` | A phase document in the layout the scripts parse |
| `templates/phases-index.md` | The phase index the scripts read |
| `templates/proposal.md` | A proposal issue body |
| `templates/adr.md` | An architecture decision record |
| `references/writing-phases.md` | How to write milestones that an agent can execute cold |
| `references/adopting.md` | How to bring an existing repository into this format |
| `references/retiring-specs.md` | What to do with the build documents once everything is built |

Resolve `{SKILL_DIR}` to this skill's directory before copying files.

## 0. Check the ground

1. Read the repository's agent files, if any (`AGENTS.md`, `CLAUDE.md`, `CLAUDE.local.md`). When the owner has a
   standards profile with project-management rules (proposals, phases, ADRs, tracking), those rules win over the
   formats here. This skill's formats follow the same shape, so they rarely conflict. Where the profile places
   proposals or ADRs in files under `spec/`, this skill's locations win; the owner chose them for repositories set up
   this way.
2. Check `git status` and the branch. Scaffold on a feature branch, never on the default branch.
3. Find the forge and its CLI: `fj` for Forgejo, `gh` for GitHub, `tea` for Gitea. Check it is signed in, such as
   with `fj whoami`.
4. Decide the mode. A repository with no code and no design gets a fresh scaffold: follow steps 1 to 4 below. A
   repository with code, design notes, task lists, or an older `spec/` tree is adopted: follow
   `references/adopting.md`, which reuses steps 1 and 2.

## 1. Ask what only the owner knows

Ask in one structured round. Offer a recommended default for each.

- Project name and a short proposal prefix, such as `BSP` for billsplit. Prefixes are permanent.
- The build branch every milestone commits to, such as `feat/initial-build`.
- The gate: the exact commands for format, code generation (if any), and test plus lint. They fill step 10 of the
  AGENTS.md workflow. Prefer one `make test lint`-style entry point.
- How tools are provided: a Nix devShell, a container, mise, or the host. This decides the command prefix used
  everywhere in AGENTS.md, such as `nix develop -c`.
- Commit subject scopes, such as `server`, `api`, `store`, `ui`, `docs`.
- Whether the owner wants checkpoint commits inside a milestone. The convention assumes yes.
- Whether a reviewer agent should run after each milestone, and where its definition lives.

Do not invent the stack, the architecture, or the dependency list. Those come from proposals and ADRs, or from the
owner.

## 2. Create the tree and the labels

```text
AGENTS.md                      from templates/AGENTS.md, placeholders filled
CLAUDE.md                      from templates/CLAUDE.md
scripts/next-milestone.sh      copied, chmod +x
scripts/milestone-context.sh   copied, chmod +x
docs/adrs/                     the first ADR, or a .gitkeep until there is one
docs/phases/index.md           from templates/phases-index.md
docs/research/                 created with the first write-up
```

Fill every `{{PLACEHOLDER}}` in the templates. Delete template sections that do not apply, such as code generation
for a project with none. Leave the architecture map, conventions, and approved dependencies as headed stubs that the
first proposals and ADRs fill in.

Create the labels on the forge: `proposal`, `designing`, `accepted`, `scheduled`, `deferred`, `rejected`,
`superseded`, and `retracted`. `fj` cannot create labels; use the forge's web UI or its API
(`POST /api/v1/repos/{owner}/{repo}/labels` on Forgejo and Gitea). Ask the owner before creating labels on a shared
repository.

Run `scripts/next-milestone.sh`. With no phases yet it prints `ALL COMPLETE`, which proves the index parses.

## 3. Write the design before any code

Work in this order. Each step is reviewed by the owner before the next.

1. Research write-ups in `docs/research/` for anything uncertain: libraries, protocols, prior art. They may be
   unproven.
2. ADRs in `docs/adrs/` for the decisions everything else rests on, such as the stack and the data model.
3. Proposals as issues, one per feature area, each with numbered proposal milestones. Create them with
   `fj issue create "PREFIX-NNN: Title" --body-file <file>`, then `fj issue edit <N> labels --add proposal`. A
   proposal starts as `draft` and must reach `accepted` before a phase may implement it. Design discussion happens in
   the issue's comments; settled answers go back into the body's Design Decisions and Decision Log.
4. Phases in `docs/phases/`, one per accepted proposal, written with `references/writing-phases.md`. The first phase
   is usually the platform scaffold: toolchain, build, gate, empty server, CI.

Add each phase to `docs/phases/index.md` and its Pending Phases list when it is written. Move its proposal from
`accepted` to `scheduled`.

The milestone scripts parse exact headings. A phase document must have:

- a `## Milestones` table whose rows are `| N.M | PREFIX-NNN Mx | description | STATUS |`,
- `## Implementation` containing `### Changes Required` with one `#### N.M Title` subsection per milestone,
- `## Acceptance Criteria` with one `### Phase N.M` subsection per milestone, as `- [ ]` items,
- optionally `## Blockers` at the end.

The index rows must be `| [N](phase-N-slug.md) | PREFIX-NNN (#issue) | description | STATUS | done/total |`.

Tickets are ordinary issues. A ticket that grows into a design question becomes a proposal: retitle it
`PREFIX-NNN: Title`, rewrite the body from the proposal template, and add the `proposal` label.

## 4. Run the build

Each agent run does one milestone and stops. Start a run with "do the next milestone" or the equivalent. AGENTS.md
tells the agent everything else: check the tree and branch, find the milestone, read its context, mark it started,
plan, implement in small steps with tests, pass the gate, prove each criterion, self-review, update the tracking
files, commit, and print a two-line summary.

When a phase completes, its work reaches the default branch through a PR whose body says `Closes #N` for the
proposal issue. Merging it marks the proposal `implemented`.

Between runs the owner reads the summary and the commit, and answers any blocker the run recorded. A blocker is a
`## Blockers` section at the end of the phase document. `milestone-context.sh` prints it, so the next run sees the
owner's answer.

What made this work, and what to protect when adapting it:

- The design is settled before code. "Planning choices" are written down for review, never decided mid-run.
- The context script keeps each run's reading small. Long phase documents are fine; whole-document reads are not.
- Acceptance criteria name the test or command that proves them. A box is ticked only after the proof is seen.
- The tracking files are part of the work. A milestone is not done until its row, the index, and the proposal agree.
- Stop conditions are generous. Visible or durable decisions (API fields, tables, routes, environment variables, UI
  flows, dependencies) always go to the owner.
- Library APIs are looked up, never recalled. Agents are told which libraries postdate their training.

## 5. Retire the build documents

When every phase is `COMPLETE`, follow `references/retiring-specs.md`: delete `docs/phases/`, most of
`docs/research/`, and the milestone scripts. Strip the milestone workflow from AGENTS.md while keeping its rules,
testing, committing, and architecture sections. ADRs and proposal issues stay where they are.

## Rules

- Never start code for a phase whose proposal is `draft`, `designing`, `deferred`, or `rejected`.
- Never renumber completed phases. Pending phases may be renumbered.
- Never put identifying details (real domains, hostnames, people's names, emails, local paths) into the templates
  you fill or the issues you write. Use placeholders such as `app.example.com`.
- Never create, relabel, or close issues on a repository the owner does not own without asking.
- Keep the owner's own standards authoritative. This skill supplies structure, not taste.
