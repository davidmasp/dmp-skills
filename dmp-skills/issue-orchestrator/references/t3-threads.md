# T3 threads

Read before launching implementation. Discover available T3 tools and inspect their live schemas/guidance; examples below describe decisions, not a frozen tool contract. Do not invoke a launch just to test availability.

## Relationship and inheritance

This explicitly invoked workflow requests **new top-level threads**, one per actionable issue. Use `t3_thread_launch`, not `delegate_task` or a native subagent. If the user instead explicitly requests delegated children, use the delegation API and its rules; do not treat these relationships as interchangeable.

By default omit `modelSelection` and mode overrides to inherit the invoking current thread's provider, model, reasoning/options, and runtime/permission/interaction modes. Do not inherit a different project default, reset options with an empty object, or select model tiers by complexity. Inspect the returned selection against the current thread when available; resolve discrepancies before work continues. Current-thread metadata can be obtained using supported thread list/read tools when needed.

Only for explicit user model preferences, call `orchestrator_capabilities` to resolve current provider/model IDs and supported option names/values, then express the requested selection using the live launch schema. Report unavailable preferences and obtain a user choice; never substitute silently. Do not grant broader runtime/permission access. Before a first `delegate_task`, capabilities are required as directed by its tool guidance, even when no model override is needed.

Confirm the T3 project corresponds to the target root checkout. Omit `projectId` to inherit only when that is the correct project; otherwise resolve its actual ID. Do not accidentally launch into the orchestrator's unrelated project or a scratch directory.

## Bases and launch

Choose the base from [worker bases](worker-briefs.md#bases). Express a **remote** base as `startFromOrigin: true` and a **local** base as `startFromOrigin: false`.

Use `workspaceStrategy = {type: "worktree", branch: <unique-issue-branch>, baseRef: <resolved-ref>, startFromOrigin: <decision>}`. Do not run `git worktree add` or ask the worker to create/move its checkout. Generate and retain a `clientRequestId` before each launch; retry a failed/lost launch with the **same** ID to avoid duplicates. Allow at most two launch retries, then reconcile through supported thread reads/listing and report unresolved status instead of creating another thread.

Record returned `threadId`, `runId`, `link`, selected model/options, and subsequently the bound worktree path/branch. Mention a thread using its returned link verbatim, never a title or bare ID. Inspect launch/checkout failures before assuming a worker started.

## Brief contents

Write each worker's brief as described in [implementation briefs](worker-briefs.md#brief-contents).

## Follow-up and completion

After launch follow with `t3_thread_read` or `t3_thread_wait` as the tools instruct. Keep IDs and read cursors; read small pages, following `nextPosition` and text offsets until the needed result is complete. For waits use the returned run ID and live timeout/continuation semantics; wait results alone do not establish Git integration. Request corrections in the same top-level issue thread with supported send tools, then read/wait for the new run. Do not start a replacement worker for a fix.

For delegated children, obey an async result's `next` exactly: if completion will wake the parent, yield rather than polling. Cancel an unneeded/replaced delegate with `task_cancel`; top-level interruption uses the top-level API. Never poll via shell watchers, schedules, or sleep loops. Context-transfer tools move information, not commits: inspect and merge the Git result explicitly.
