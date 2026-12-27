# CLAUDE.md

@AGENTS.md

## Claude Code notes

- `AGENTS.md` is the source of truth for how to work in this repo. Where the owner's general standards say never to
  commit, `AGENTS.md` wins: the owner asked for checkpoint commits on the build branch.
- After each milestone, run the reviewer as a subagent. Pass it the phase milestone and the proposal milestone.
  <!-- Name the reviewer definition's path here, or delete this item if there is none. -->
- Use LSP for definitions, references, and diagnostics when it is available. Check diagnostics after edits.
- You may delegate independent work to subagents. Parallel subagents must touch disjoint files, and each commits only
  its own paths with `git commit -m "<subject>" -- <paths>`.
