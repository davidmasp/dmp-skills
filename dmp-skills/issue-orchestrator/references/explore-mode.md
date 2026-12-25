# Explore mode

A pre-implementation check. Each selected issue gets its own read-only thread, **in the root checkout with no new worktree or branch**, that investigates the questions it raises and discusses them **with the user, in that thread**. When the user approves a proposal, the thread comments it on the issue and changes the label from `explore` to `agent`, making it eligible for a later implementation run.

The orchestrator only selects, organizes, and launches; it then ends its turn. It does not wait for threads, relay the discussion, or start implementation. Nothing is edited, committed, pushed, or merged by anyone in this mode.

## Select and organize

Complete preflight (`SKILL.md` section 1) first. Default eligibility is **open**, **authored by the authenticated user**, **labeled `explore`**, and **not labeled `human`**. Use the host reference's exhaustive selection with `explore` in place of `agent`. Explicit issue lists override these defaults.

Read each issue's full body, all comments, and enough code to identify its actual questions. Then sort the issues:

- **Already being explored:** an open thread named `explore #<issue>` exists for it. Do not launch another; list it.
- **Ready:** its questions can be discussed now.
- **Waiting:** its questions depend on a decision still open in another issue. Do not launch it; name the issue it waits for.

If ready issues overlap (same component, or competing answers), still launch one thread each, but name the related issues and the shared decision in every affected brief. Launch at most 4 threads per run unless the user sets another number, because each one needs the user's attention. Prioritize issues that unblock others. Issues not launched keep `explore`, so the next explore run picks them up.

## Launch

All threads share the root checkout and read its current branch. Confirm that it is the main worktree and on the intended integration branch (normally the default branch). If not, ask the user; do not switch branches. Uncommitted user edits may stay, but list them in each brief so that threads do not mistake them for committed code. Record the HEAD SHA.

Use your own agent and model unless the user asked for another. Name each thread `explore #<issue>: <short title>`; later runs find it by that prefix.

**Orca:** use a user-facing launch, not `orchestration worker-start`: supervised workers report once and close, while these chats must stay open for the user. Load `ORCA skills get orca-cli`, check `ORCA agent launch --help`, then look for existing explorations by title in `ORCA agent list --worktree active --json`. For each issue, write the brief to a temporary file outside the repository and run:

```text
ORCA agent launch --agent <your own agent id> --worktree active --prompt "$(cat <brief-file>)" --json
ORCA chat rename --session <id from the launch> --name 'explore #<issue>: <short title>' --json
```

If the launch opened a terminal instead of a chat, name it with `ORCA terminal rename --terminal <handle> --title <name>`. If a launch reply is lost, retry only with the `--retry-launch` ID it prints. Do not link issues to the main workspace or change its status or comment.

**T3:** launch a top-level thread following the inheritance, project, and retry rules in [T3 threads](t3-threads.md), but not its worktree strategy: choose the live schema's option for running in the project's existing checkout. If there is none, ask the user before using a worktree. Do not wait on the run. If the schema offers a read-only or planning mode that still lets the thread run the issue utility, use it. Find existing explorations through the supported thread listing.

Finish with one row per issue: issue link, main question, thread name and link or ID, and state (launched, already open, waiting, or deferred). Suggest an order for the discussions.

## Brief for each thread

The thread does not have this skill loaded, so the brief must be self-contained. Include:

1. **Context:** issue URL, the problem in your own words, the questions to settle, relevant paths, related issues and shared decisions, the HEAD SHA, and any uncommitted user edits.
2. **Read-only rule:** this is the user's main checkout, shared with other threads. Do not create, edit, or delete repository files; do not stage, stash, commit, switch branches, create worktrees, push, or open PRs, even for a trivial fix. Reading, searching, Git history, and existing checks that leave the checkout unchanged are fine. If the user asks for a change here, explain that it belongs in the implementation run and add it to the proposal. Temporary files go outside the repository.
3. **First reply:** investigate before asking anything. Report the answer to each question with `file:line` evidence, realistic options with trade-offs, a recommendation, and the decisions only the user can make. Look up facts; do not ask the user for them. Then stop and wait for the user.
4. **Discussion:** settle open decisions with the user, a recommendation for each. Do not touch the issue during this phase.
5. **Finish:** the rules and template below, with the exact comment and label commands for this host, repository, and issue taken from the host reference.

### Finish (copy into the brief)

When the decisions are settled, show the user the exact comment and the label change, and ask for approval. Only explicit approval of that draft authorizes posting; silence, general agreement during discussion, or this brief does not. Then choose the outcome:

| Outcome | Comment | Labels |
| --- | --- | --- |
| Ready to implement | Proposed implementation | add `agent`, remove `explore` |
| Settled, nothing to implement | Findings and conclusion | add `human`, remove `explore` |
| Undecided or paused | None, unless the user wants a progress note | keep `explore` |

Before posting, confirm that you changed no files. The checkout may have moved during the discussion: if HEAD differs from the starting SHA, check whether the relevant code changed, and update the proposal and get approval again if it matters. Never revert or clean up changes you did not make. Then re-read the issue. If it was closed, relabeled, or changed in scope, tell the user instead of proceeding. Post the comment, confirm it exists, and only then change labels, preserving all others. Re-read to verify; never retry a comment without checking whether it was posted. Leave the issue open. If it should be split, propose the split and create issues only if the user approves.

```markdown
## Proposed implementation

Explored at `<full current HEAD SHA>`; approved by the user.

**Goal:** <observable result>

**Decisions**
- <decision>: <reason, and the alternative rejected if it matters>

**Approach**
- <component or path>: <change>

**Acceptance criteria**
- <observable check or test>

**Out of scope:** <items>

**Depends on / risks:** <issues, assumptions, or "none">
```
