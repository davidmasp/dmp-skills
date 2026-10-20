---
name: aidocs
description: Organize project documentation across README.md, docs/, and agent-facing aidocs/ notes, keeping human guidance concise and detailed working context available to agents.
---

# Aidocs

When documenting or updating a project, follow its existing structure and conventions where practical.

- Use `README.md` and `docs/` for short, clear information that helps people understand and use the project.
- Use `aidocs/` for detailed audits, investigations, handoffs, and other context that helps agents continue work. Keep notes focused and useful to a future task.
- Put important conclusions and practical limitations in the human documentation. Link to or summarize supporting detail in `aidocs/` where useful; do not make readers depend on private agent notes for essential guidance.
- By default, leave `aidocs/` out of Git: do not stage or commit it unless the user explicitly asks to track it. Check Git status before finishing. If local ignore handling is needed, prefer repository-local exclude settings; do not change shared ignore rules without a reason.
