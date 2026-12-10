---
name: antipatterns
description: Review R, Python, and Rust code with bundled Semgrep antipattern rules, fix findings that are safe to correct, and justify task-required exceptions. Use only when the user explicitly invokes $antipatterns or requests this skill.
disable-model-invocation: true
---

# Antipatterns

Run this workflow only on explicit invocation. Keep the scan and edits within the
user's requested files or project; default to the current project when no narrower
scope is given.

## Scan with uvx

Use the bundled [Semgrep rules](references/antipatterns.yml). Resolve this path
relative to the installed skill directory, including when the skill is symlinked;
do not look for it relative to the project being scanned.

Run from the target project root, substituting the actual absolute rule path and
requested scan targets:

```sh
uvx semgrep scan --config "/absolute/path/to/antipatterns/references/antipatterns.yml" \
  --metrics=off --disable-version-check --json <targets>
```

Read the JSON findings and scan errors, together with stderr and the exit status.
A successful exit alone does not mean there are no findings. Check which files
were scanned and whether parsing failures, timeouts, or ignored files limited
coverage. If execution fails, report the blocker and any partial results; do not
claim a clean scan. Use `uvx` rather than installing Semgrep globally or adding it
to the target project's dependencies.

## Review and fix

Inspect each finding's source and relevant callers or tests before editing. Read
the matching rule in the YAML reference when its intent or detection limits matter.
Treat matches and severity as review signals, not proof of a bug.

- Fix findings whose correction is low risk and preserves the task's required
  behavior. Make focused edits; do not refactor unrelated code to satisfy a rule.
- For R, preserve useful diagnostics, prefer explicit handling of expected
  conditions over suppressing all warnings, and check scope and execution order
  before moving a script's main wrapper to top level or replacing `setwd()`.
- For Python, handle the expected exception meaningfully or let it propagate;
  avoid cosmetic logging that conceals a failed operation.
- For Rust, consider error propagation or contextual handling. An `unwrap()` may
  be justified by an established invariant; do not replace it mechanically.

When a flagged pattern is necessary to satisfy a concrete task requirement and
cannot safely be corrected, retain it and explain the requirement, supporting
evidence, and what a replacement would break. Do not invent a task justification
from the code alone. Report false positives separately from necessary exceptions
and from unresolved findings that lack enough evidence for a safe fix. Do not
weaken rules, add suppressions, or exclude files just to obtain a clean scan.

## Verify and report

Run the relevant project checks for the changes, then rerun the same Semgrep
command over the same targets. Review remaining findings and new scan errors.
Stop when safe fixes are complete and every remaining finding is accounted for;
zero findings is not required when retaining justified exceptions.

Summarize what changed and the verification results. For each retained finding,
give its rule ID and file/line, its disposition, and a concrete reason. Explicitly
identify task-required exceptions and explain why correcting them would conflict
with the task. State coverage limits or checks that could not run.
