# Worker bases and implementation briefs

Read before launching implementation with any backend. The backend reference ([T3](t3-threads.md) or [Orca](orca-threads.md)) says how to express these decisions in its launch call.

## Bases

Inspect the remote's default branch (repository metadata and Git refs, not an assumed `main`/`master`). Fetch/update only the required refs when permitted, without discarding local commits. Respect the user's requested base first:

| Work | Base | Kind |
| --- | --- | --- |
| Independent; no requested base | Remote default as `origin/<default-branch>` | remote |
| No remote, after user-resolved host/repo preflight | Actual local default branch | local |
| Required unpublished commits or dependent work | Actual local branch/ref containing prerequisites | local |
| Explicit user base | Requested, resolved ref; preserve any required local commits | local for local/unpublished bases; remote only for a requested remote base |

Default dependents start after prerequisite integration/validation on the local integration branch. Record its full base SHA and verify prerequisites are reachable; never refresh from a stale remote in place of required local commits. Multiple prerequisites must all be available on the chosen base before launch. If a requested base conflicts with essential prerequisites, resolve that conflict before starting.

## Brief contents

Give each worker a self-contained task, adapted to the issue:

- Source issue URL and a rewritten explanation of the problem and user-visible result.
- Acceptance criteria and relevant edge cases; distinguish requirements from assumptions.
- Repo/worktree context, applicable guidance, precise base/prerequisite SHAs, relevant paths/code, and known baseline failures.
- Scope boundaries, tests/checks needed for the behavior, and any cross-issue coordination.
- One focused implementation commit, following repo commit conventions, with a clean worktree. Amend/squash corrections within that issue branch. If already implemented, verify existing evidence and add regression coverage only if useful; never create an empty commit.
- Handback: summary, full implementation or existing SHA, branch, absolute worktree path, check commands/results, limitations, and blockers.
- The orchestrator owns issue comments/labels/state, workspace metadata, review, and root integration. No recursive delegation, push, PR creation, issue mutations, root merges, or unrelated changes without separate user instruction.
