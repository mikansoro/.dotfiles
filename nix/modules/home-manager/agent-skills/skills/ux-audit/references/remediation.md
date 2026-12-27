# Fixing findings and opening PRs

Follow this only when the user asks to fix the findings. The audit itself never changes code.

The repository's own rules come first: its agent files, commit convention, gate, and branch rules. This file fills
the gaps they leave.

## Before the first fix

1. Check that the audit ran against the commit you are fixing. The report header records it. If the default branch
   has moved since, say so, and re-capture the affected screens on the new tip before using them as "before".
2. Branch off the latest default branch. Work in the repository's worktree tool if it has one.
3. Sort the findings into three groups and show the user the list:
   - Fix now: the change is local and settles no visible or durable decision.
   - Ask first: the fix adds an API field, a route, a table, a dependency, or a new UI flow, or it reverses a
     decision recorded in an ADR or in code comments. Ask before building it.
   - Not here: the fix needs design work, or the user declined it. File it as an issue (see below).

## Commits

- One fix per commit. A fix that touches the same component for two findings may share a commit when splitting it
  would leave a broken intermediate state.
- The subject names the user-visible change, not the finding: `ui: keep the add button readable on primary`, not
  `ui: fix F-014`. Finding IDs point into a gitignored report, so they mean nothing in `git log`.
- The body, when there is one, gives the evidence in one or two sentences. Measurements make the best bodies:
  "The light label on primary 500 measured 3.62:1. Primary 700 clears the 4.5:1 that 16 px text needs."
- Commit only your own paths: `git commit -m "<subject>" -m "<body>" -- <paths>`. Parallel agents fixing different
  findings must touch disjoint files.
- Add or update a browser test for every fixed flow when the repository has a browser suite. Run the gate before each
  commit and the browser suite before opening the PR.

## Grouping into PRs

- Group commits that a reviewer would judge together, such as all form feedback fixes, into one PR.
- Give a change that reverses an existing design its own PR, so the user can accept or reject it alone. Open it with
  "Proposal for ..." and name the findings it answers.
- When two PRs touch the same files, say which one conflicts with which, and that whichever lands second merges the
  default branch and resolves it.
- File every "Not here" finding as an issue before opening the PR, so the PR can link to it. Use the repository's
  proposal label when the fix needs design, and a plain issue otherwise. Include the evidence screenshot path and
  the measurement.

## Before and after screenshots

Every PR that changes what a user sees carries before and after screenshots as PR attachments.

1. Before is the audit's own capture of the base commit: `{OUT}/{profile}/{route}/{state}/viewport.png`, or
   `full.png` when the fix sits below the fold.
2. After is a fresh capture of the same route, state, and profile on the branch. Use the same seed data, the same
   session setup from step 1 of the audit, and the same capture commands. Save it under `{OUT}/after/`, which is
   already gitignored with the rest of `{OUT}`.
3. Look at each pair before using it. The after image must show the fix and nothing that was not there before, such as
   a stray toast or a different record.
4. Pick the pairs that show each headline change best: two to eight per PR. A pair that looks identical at a glance
   is not worth a row.

Never commit screenshots to the repository, and never upload them to a third-party host.

### Uploading

Attachments need a PR number, so open the PR first and add the screenshots after.

1. Write the body to a file under `{OUT}`, with the screenshots table holding placeholders.
2. Create the PR from that file, such as `fj pr create "<title>" --base main --head <branch> --body-file <file>`.
3. Upload the images:

   ```bash
   {SKILL_DIR}/scripts/upload-pr-images.sh <PR> before-home={OUT}/iphone/home/populated/viewport.png \
     after-home={OUT}/after/iphone-home.png
   ```

   It prints one `NAME URL` line per image. It works on Forgejo and Gitea, reading the token from forgejo-cli's key
   file without printing it.
4. Put the URLs into the table and update the body, such as `fj pr edit <PR> body "$(cat <file>)"`.
5. Read the PR back, such as with `fj pr view <PR>`, and check that every image URL is in it.

On a forge without an attachment API, ask the user how they want screenshots shared.

## PR body

Follow the repository's PR template or recent PR history when it has one. Otherwise use this shape. Keep each section
under six lines; the screenshots table does not count.

```markdown
Fixes the findings from the YYYY-MM-DD UX audit, phone and desktop.

- One sentence per user-visible change, most important first.
- Name the finding IDs at the end of a bullet when the user has the report, such as (F-006, F-011).

Also: one short paragraph of smaller fixes, collapsed into a list of areas.

Not here: deferred findings with their issue numbers, and findings kept as designed with one reason each.

Testing: the gate and browser suite commands, and their pass counts.

## Screenshots

Before is the audit capture of `main`; after is this branch with the same seed data.

| | Before | After |
|---|---|---|
| Home: what changed, in a few words | <img src="BEFORE_URL" width="280"> | <img src="AFTER_URL" width="280"> |
| Edit form: what changed | <img src="BEFORE_URL" width="420"> | <img src="AFTER_URL" width="420"> |
```

- The title follows the repository's commit subject convention, such as `ui: fix the UX audit findings`.
- Use width 280 for phone captures and 420 for desktop captures, so a phone pair and a desktop pair both fit across
  a normal screen.
- The row label says what to look at, not which finding it is.
- Name new API fields, migrations, or reversed decisions in the body, so the reviewer does not find them in the diff.
