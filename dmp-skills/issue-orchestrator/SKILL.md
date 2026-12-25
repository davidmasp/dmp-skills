---
name: issue-orchestrator
description: Explicitly orchestrate GitHub or GitLab issues through separate worktree workers in T3 Code or Orca, review and merge their commits locally, optionally push them, and hand open issues back for human review. Also has an explore mode that opens read-only discussion threads for issues labeled explore and turns approved proposals into agent-ready issues. Use only when invoked as $issue-orchestrator; honor narrower requests such as triage-only.
disable-model-invocation: true
---

# Issue Orchestrator

## Choose the mode

- **Explore:** the request asks to explore, discuss, or pre-check issues, for example `$issue-orchestrator explore`. Complete section 1, then follow [explore mode](references/explore-mode.md) instead of sections 0 and 2–5. Its threads run in the root checkout without worktrees; no code is edited or merged.
- **Implement (default):** everything below.

Run one mode per invocation; never continue from explore into implementation on your own. The usual label path is `explore` → `agent` → `human`.

## Implementation scope

Explicit invocation authorizes this workflow within the user's scope: one new top-level worker in a separate backend-created worktree per actionable selected issue, followed by orchestrator review, local Git merge, validation, and issue handoff. Honor explicit issue lists, filters, base branches, model preferences, and narrower modes. Triage-only does not launch implementation workers or perform success handoffs. Pushing the integration branch follows the publish mode in section 0; other pushes, PR/MR creation, and closing issues require separate authorization.

## 0. Settle the publish mode before anything else

Explore runs skip this section. Otherwise, decide the publish mode from the user's request alone, before any tool call:

- **Push:** the request explicitly asks to push before commenting, for example "push changes before commenting resolution on the issues". Each validated integration is pushed before its issue comment (section 4).
- **Local:** the request explicitly says not to push, for example "keep it local" or "do not push". Nothing is pushed, and comments state that the commit is local/unpublished.

If the request states neither, or is ambiguous or contradictory, **stop and ask the user** to choose Push or Local. Do nothing else until they answer: no preflight, issue reads, launches, or mutations. Triage-only runs integrate nothing and skip this question. Record the mode and report it at the end. Push mode authorizes only the integration-branch push in section 4; force-pushes, other refs, PR/MR creation, and closing issues still need separate authorization. Workers never push.

## 1. Gate all issue work on preflight

Before listing/reading issues, planning implementation, launching workers, or mutating issues:

1. Locate the intended root checkout. Perform only minimal read-only inspection: checkout/status, `origin`, safe host configuration, and local tool help/version. Normalize origin's effective fetch URL(s), including SSH aliases, into service, actual host, and repository path; redact embedded credentials. Select exactly one utility: GitHub → `gh`; GitLab → `glab`. Recognize self-hosted instances from reliable local configuration/repo guidance or user confirmation, not a hostname guess. Do not choose another remote/mirror. Missing, unsupported, conflicting, or ambiguous origin requires the user to identify host/repository and utility before continuing.
2. Read only the selected host reference: [GitHub](references/github.md) or [GitLab](references/gitlab.md). Confirm the utility is installed and consult its current `--version`/`--help`; their flags differ. Bind requests to the actual host and repository, including self-hosted namespaces. Verify host-specific authorization/login, determine the current authenticated username through that utility, and verify read access to the intended repository. All checks must pass before issue work. If identity cannot be determined, ask the user before proceeding.
3. Classify failures: sandbox/network/TLS denial is not proof of invalid login; a repository 404 may mean missing access or a wrong path. Resolve the actual restriction before suggesting reauthentication. Never switch utilities or silently fall back to a browser/connector. Never request, print, or embed credentials in ordinary chat, logs, or briefs; use a supported secret/login flow when needed.
4. Select exactly one worker backend: an explicit user choice; otherwise **Orca** when running inside Orca (`ORCA_CLI_COMMAND` is set or `orca worktree current` identifies the workspace), or **T3** when T3 thread tools are available. If both or neither apply, ask. Never switch backends mid-run or substitute native subagents.
5. **Orca only:** the orchestrator must run in the repository's **main worktree**. Check it as [Orca workers](references/orca-threads.md#run-only-from-the-main-workspace) describes. If the session is in a linked worktree, stop and tell the user to relaunch from the main workspace; do not read issues or continue from another directory.

Use this same utility for identity, issue reads, comments, and labels, and this same backend for workers, throughout the run. If the target changes, repeat preflight.

## 2. Select, understand, and sequence

Default eligibility is the intersection of **open**, **authored by the authenticated user**, **labeled `agent`**, and **labeled neither `human` nor `explore`** (an `explore` label means its questions are still open). Exhaust pagination; a first page or arbitrary high limit is insufficient. Explicit issue lists/filter directions override the corresponding defaults, without expanding to unrelated issues. Never add `agent` merely to select an issue, and never implement a `human` issue under default selection.

Read each selected issue's full body and all comments/discussions, exhausting pagination and nested collections. Inspect relevant repository instructions and code; labels alone do not establish intent or readiness. If the authenticated user's account posted a `## Proposed implementation` comment from explore mode, use the latest one as the agreed scope and decisions, together with any later comments. Check it against the current code, since it records the SHA it was explored at; if it no longer fits, raise that instead of silently redesigning it. Follow prerequisites for context without silently adding them to implementation scope. Recheck eligibility before launching and before handoff if another actor may have changed the issue.

Inspect root HEAD, branch, index, unstaged/untracked edits, and the intended integration branch. Preserve user work; do not reset, discard, stage, commit, or stash their edits without authorization. Establish relevant baseline checks and record pre-existing failures separately. Uncommitted changes are not copied to worker worktrees; if essential to the task, settle their handling before launch.

Maintain a compact ledger, updating it at each transition:

| Issue/link | Prerequisites/status | Provider/model/options | Worker link/IDs (T3 thread/run or Orca run/dispatch) | Worktree/branch/base | Implementation SHA | Integrated SHA | Checks/push/handoff |
| --- | --- | --- | --- | --- | --- | --- | --- |

Assess intent, scope, acceptance criteria, readiness, and dependencies. Parallelize independent issues within capacity. Launch dependents after prerequisites have been integrated and validated, using that actual local base. Ordering is a scheduling decision, not a blocker. Do not silently implement an unselected prerequisite; clarify scope if essential.

For real blockers (essential missing requirements/access, unavailable external prerequisites, or an unresolvable dependency cycle), explain the reason and needed resolution on the issue through the selected utility, add `blocked` while preserving other labels, and leave it open and unimplemented. Continue independent work. If access prevents the comment/label, record that failure honestly. Never turn blocked work into a `human` success.

## 3. Launch intent-based implementation workers

Read [worker bases and briefs](references/worker-briefs.md), then only the selected backend reference: [T3 threads](references/t3-threads.md) or [Orca workers](references/orca-threads.md). Inspect live schemas, guidance, and help; top-level workers and delegated children are different relationships. If the backend is unavailable, explain that worktree workers cannot be launched; do not claim they started or replace them silently.

Launch through the backend so that it creates and binds each worktree before the worker starts; shell worktrees or workspace instructions inside a prompt are insufficient. Give each launch a unique branch or worktree name and an explicit base, and make retries idempotent as the backend reference describes. Default to the invoking **current session's** agent/provider/model/reasoning/options and permission/runtime modes. Do not introduce difficulty tiers or choose another model unless the user explicitly requests it.

Rewrite each issue as a self-contained brief describing its problem, observable acceptance criteria, repo context, prerequisite commits, scope, edge cases, tests, and expected handback, with its source link. Do not merely paste the issue. Require one focused implementation commit, a clean worker worktree, and full SHA/branch/path/checks/blockers. Already satisfied issues need verification and meaningful regression coverage only when warranted; no fabricated implementation or empty commit.

Keep review, integration, issue mutations, and backend workspace metadata with the orchestrator. Workers must not comment, change labels, close issues, recursively delegate, push, create PRs, or merge into the root checkout unless separately instructed by the user. Track returned IDs/links and use the backend's supported reads, waits, or wakes; context transfer does not integrate Git changes.

## 4. Review and merge into the original checkout

Review the actual diff, acceptance criteria, worker checks, commit count, and worktree cleanliness. Run checks appropriate to the change; request corrections from the same issue worker when needed. Keep one focused implementation commit per issue, including fixes. For an already satisfied issue, verify existing evidence and a SHA reachable from the integration branch; do not invent a new commit.

Integrate in dependency order into the requested original/root checkout and integration branch through **Git merge**:

- If the worker contributes exactly one issue commit and root HEAD is its parent, use `git merge --ff-only <issue-branch>`.
- Otherwise use `git merge --squash <issue-branch>`, review the staged result, then create one focused issue commit following repo commit conventions. Account for integrated prerequisites so they are not duplicated. Do not add a second merge commit or substitute cherry-pick.

Recheck root state before every integration. Check base ancestry and the proposed merge delta: required baseline/prerequisite history must already be integrated; do not fold unrelated base commits into an issue's squash commit. Resolve base discrepancies within the authorized scope before merging. Keep user edits out of issue commits; if safe integration cannot preserve them, leave integration pending and obtain the needed user decision while continuing unaffected work. Resolve routine conflicts preserving both intended changes. Inspect the resulting diff/history and retest the combined result. A failed merge/check remains integration or validation pending, not complete.

Merging never removes the worker's worktree; leave it for human review. Record worker and final integrated SHAs separately: squashing changes the SHA. Reports and issue comments use the **final integrated SHA**. Avoid issue-closing commit/PR keywords.

### Publish (Push mode only)

After an issue's integration and validation succeed, and before its issue comment:

1. Push to the integration branch's configured upstream on the preflight remote. If it has no upstream or the upstream points elsewhere, ask before pushing.
2. Before the first push of the run, fetch the upstream and list `git log <upstream>..<integration-branch>`. Every listed commit must be one of this run's integrated issue commits. If the user's own unpushed commits are there, ask before publishing them.
3. Run `git push <remote> <integration-branch>`. Push only that branch; never force-push and never push worker branches. Pushing after each issue or after several consecutive validated issues are both fine, as long as each push happens before those issues' comments.
4. If the push is rejected because the remote moved, do not rebase or merge the remote changes on your own; rebasing would change integrated SHAs. Mark the affected issues **publish pending**, hold their comments, ask the user how to reconcile, and continue work that does not need publishing.
5. Verify that the remote branch contains each final integrated SHA (fetch, then `git merge-base --is-ancestor <sha> <upstream>`). For an already satisfied issue, its existing SHA must also be on the remote.

## 5. Hand successful work back to a human

Only after review, integration (or verified existing satisfaction), validation, and in Push mode publication succeed:

1. Re-read issue state. If another actor closed the issue or changed its scope/eligibility, reconcile before mutating it; do not reopen it automatically. Through the same utility, post a concise comment with actual work/evidence, full final integrated SHA, tests/results, and real limitations. In Push mode, link the pushed commit using the host reference's commit URL; in Local mode, explicitly state that the commit is local/unpublished.
2. After the comment is confirmed, **add `human` and remove `agent`** (with Orca, also update the workspace's local tag/status), preserving all unrelated labels. Ensure necessary labels exist if creation is authorized; do not overwrite existing label definitions. Remove `blocked` only if this run applied it and its reason is now resolved. Never clear an unresolved blocker. Leave the issue **open** unless the user explicitly requests closing.
3. Verify the final comment, labels, and state. After ambiguous/partial failures, re-read before retrying; do not duplicate comments or workers. Allow at most two retries of a failed external mutation after reconciliation, then report the unresolved failure. An integrated implementation with failed comment/labels is a handoff failure, not unimplemented work.

Finish with per-issue outcomes, final integrated commits (or existing evidence), returned worker links/handles verbatim (T3 links, Orca workspace selectors and dispatch IDs), validation, blockers/failures, and local-versus-pushed status. Include the publish mode, pending integrations, publish-pending issues, and partial handoffs explicitly.
