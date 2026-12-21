# Orca workers

Read before launching implementation with Orca. This file maps the orchestrator's rules onto Orca; it does not restate how Orca works.

## Load Orca's own guide first

Resolve the Orca executable as the installed `orchestration` skill describes (`ORCA_CLI_COMMAND` first), then load the version-matched guide once:

```text
ORCA skills get orchestration
```

That guide is authoritative for `worker-start`, `send`, `reply`, wakes, retries, recovery, and teardown. Load only the references it names for the situation at hand (for example `references/parallel-start.md` when starting several workers). Use `ORCA <command> --help` for worktree metadata commands. If this file and the live guide or help disagree, follow the live guide and keep this file's policy intent.

## Run only from the main workspace

The orchestrator runs in the repository's main worktree and integrates there. Before any issue work, confirm with both:

```text
ORCA worktree current --json        # result.worktree.isMainWorktree must be true
git rev-parse --path-format=absolute --git-dir --git-common-dir   # both lines must match
```

If either check fails, or Orca cannot identify the current workspace, **stop and tell the user** to relaunch the skill from the main workspace. Do not `cd` to the main checkout and continue, and do not read issues first. The integration branch is the branch checked out in the main worktree; if the user asked for a different one, ask before switching branches.

## Existing issue workspaces

Before launching, check whether an issue already has a workspace: `ORCA worktree list --json` (linked issue fields) and `ORCA reference find <issue-url>`. If one exists from earlier orchestration, inspect its branch and commits and continue there (`send` to a worker you started in this Run, otherwise `worker-start --worktree <selector>`) instead of creating a second workspace. If it looks like the user's own work, do not touch it; ask.

## Launch

Choose the base from [worker bases](worker-briefs.md#bases) and write the brief from [implementation briefs](worker-briefs.md#brief-contents) to a file. Start one worker per actionable issue in a new child worktree of the main workspace:

```text
ORCA orchestration worker-start --environment local --worktree new-child \
  --name <issue-branch-name> --base-branch <resolved-ref> \
  --agent <your own agent id> --task-title '<issue ref>: <short title>' \
  --spec-file <brief-file> --json
```

- **Name:** derive a unique, readable name such as `issue-<iid>-<slug>`. `worker-start` has no `--branch` flag in current versions, so Orca names the branch; record the actual branch and worktree path from the receipt (or `ORCA worktree show`). If `--help` now lists `--branch`, pass an explicit unique branch.
- **Base:** a remote base is `origin/<default-branch>`; a local base is the local branch name (for dependents, the integration branch after the prerequisites were merged). After start, verify the worktree's base SHA and that prerequisite commits are reachable.
- **Agent and model:** `--agent` is the agent you are running as. Add `--model`/`--effort` only for an explicit user preference, as the guide describes; never pick models by difficulty.
- **Retries:** follow the guide. Never restart a failed start with a fresh request; use only what the CLI prints (`--retry-request`, recovery reference). Inspect failures before assuming a worker started.
- **Parallelism:** start independent workers together as the guide describes, then end your turn. Orca wakes you; never poll.

Record the Run ID, Task ID, `dispatch:<id>`, workspace selector, path, branch, and base SHA in the ledger.

## Tag the workspace in Orca

Right after a successful start, link the issue and set the board status on the worker's workspace:

```text
ORCA worktree set --worktree <selector> --issue <number> --workspace-status in-progress --json          # GitHub
ORCA worktree set --worktree <selector> --gitlab-issue <iid-or-url> --workspace-status in-progress --json  # GitLab
```

Move the status as the issue moves: `in-progress` while implementing and in review; `in-review` after a successful integration and `human` handoff. Leave `completed` to the user. For a blocker on an issue that already has a workspace, set `--comment 'blocked: <reason>'`. These are local metadata only and never replace the issue comment and labels on the host. If the board uses custom status ids, map to the closest ones or ask.

## Results and corrections

A worker reports with `worker_done`; read more output with `ORCA orchestration worker-read --dispatch <id>`. Send review corrections to the same worker with `ORCA orchestration send --to dispatch:<id>`, even after it finished; do not start a replacement worker for a fix. A `worker_done` report does not integrate anything: review and merge the Git result yourself.

## Merge without removing the workspace

Integrate from the main worktree with the Git merge rules in `SKILL.md`. Git can merge a branch that is checked out in another worktree, and Orca never removes a workspace by itself, so the issue workspace stays in place for human review:

- Run `git merge --ff-only <issue-branch>` or `git merge --squash <issue-branch>` in the main worktree. Never check out the issue branch in main.
- Before merging, confirm the worker is done and its worktree is clean (`git -C <worktree-path> status --porcelain`).
- Do not run `ORCA worktree rm` or delete the issue branch. Removal is the user's decision after review.
- After a squash merge the issue branch is not an ancestor of the integration branch. If a fix is needed later, have the worker rebase its branch onto the integration branch first, so that the next squash carries only the fix.

Finished workers close their chat on their own, but the workspace stays. Follow any `next` that `worker-list` prints.

## Final report

For each issue, include the workspace name/selector, path, branch, and `dispatch:<id>`. List workspaces left in Orca for review. You may suggest `ORCA worktree rm --worktree <selector> --delete-branch` as a later cleanup step, but do not run it.
