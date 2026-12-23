# GitLab through glab

Read only after origin identifies GitLab, including a reliably identified self-hosted instance. Examples use `issue_host` (actual API host), `issue_repo` (full canonical GitLab repository URL), `issue_project` (numeric project ID or URL-encoded full namespace/path), `issue_user`, and project-scoped `issue_iid`. These are not global issue IDs. Check installed help before applying examples. These flags/defaults were checked with glab 1.100.0; do not require that exact version.

## Preflight

```bash
glab --version
glab auth status --help
glab api --help
glab auth status --hostname "$issue_host"
glab api --hostname "$issue_host" user
glab repo view "$issue_repo" --output json
```

Never use `--show-token`. Parse `username` from the authenticated `/user` response; do not hardcode it, infer it from Git author config, or substitute an assignee. Confirm repo metadata matches origin and retain its numeric ID, `default_branch`, and `web_url` for commit links (`<web_url>/-/commit/<full-sha>`). Full repository URLs and `api --hostname` avoid routing a self-hosted project to gitlab.com. Respect the configured API endpoint/scheme/port; if unresolved, ask instead of guessing or trying gh.

## Exhaustive selection and context

```bash
glab issue list --help
glab issue list --repo "$issue_repo" --author "$issue_user" \
  --label agent --not-label human --output json --page 1 --per-page 100
```

For the checked version, help explicitly says **defaults to open items**; `--all` includes other states, and `--closed` requests closed items. The hidden `--opened` flag is deprecated; the documented open default is sufficient. Verify the installed default or supported explicit open-state option; do not invent `--state open` by analogy with gh. If it cannot express a known open-only query, use a documented `glab api` GET for project issues with `state=opened` and equivalent author/label exclusions, after checking supported API parameters. Verify every retained record's open state, author, and labels.

Increment `--page` until an empty page (keep page size fixed), deduplicate by project/IID, and record any pagination failure instead of silently accepting partial results. Honor explicit overrides without broadening scope. Do not confuse `--all` with “all pages.”

Read each full issue and all discussion pages through the same utility:

```bash
glab issue view "$issue_iid" --repo "$issue_repo" --output json
glab api --hostname "$issue_host" --paginate \
  "projects/$issue_project/issues/$issue_iid/notes?per_page=100"
glab api --hostname "$issue_host" --paginate \
  "projects/$issue_project/issues/$issue_iid/discussions?per_page=100"
```

Parse paginated JSON structurally and read full note bodies, including relevant system/dependency context. Follow any nested pagination. `issue view --comments` is paged (`--page`/`--per-page`), so a single invocation is insufficient. Retain discussion grouping where it affects interpretation.

## Comments and label deltas

Check `glab issue note --help`, `glab issue update --help`, and `glab label create --help`.

```bash
glab issue note "$issue_iid" --repo "$issue_repo" --message "$comment_text"
glab issue update "$issue_iid" --repo "$issue_repo" --label human --unlabel agent
```

Pass comment text as a safely quoted argument, never executable shell interpolation. For multiline content, serialize `{"body": <exact text>}` into a temporary JSON file using a JSON library, then use `glab api --hostname "$issue_host" --method POST "projects/$issue_project/issues/$issue_iid/notes" --input "$comment_json"`. Do not assume a gh-style `--body-file` exists for `issue note`.

`--label` adds; `--unlabel` removes. For a real blocker post its reason and add `--label blocked`; remove this run's resolved blocker with `--unlabel blocked`. Preserve unrelated labels.

Inspect labels with `glab api --hostname "$issue_host" --paginate "projects/$issue_project/labels?per_page=100"`. If missing and authorized, use `glab label create --repo "$issue_repo" --name <name> --description <purpose>`. Re-read issue and note pages to verify comment, labels, and open state before retries. No normal handoff calls `issue close` or reopens an issue another actor closed.
