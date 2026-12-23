# GitHub through gh

Read only after origin identifies GitHub. Examples use shell variables `issue_host`, `issue_repo` (`HOST/OWNER/REPO`), `issue_path` (`OWNER/REPO`), `issue_user`, and `issue_id` resolved from preflight. Quote arguments and parse structured output; do not interpolate issue text into shell code. Check installed help before applying examples. These flags were checked with gh 2.103.3; do not require that exact version.

## Preflight

```bash
gh --version
gh auth status --help
gh api --help
gh auth status --hostname "$issue_host" --active --no-refresh
gh api --hostname "$issue_host" user --jq .login
gh api --hostname "$issue_host" "repos/$issue_path"
```

`--no-refresh` keeps this auth check read-only; omit only if unsupported and use an equivalent non-mutating check. Never use `--show-token`. Require a successful authenticated identity response; public repo readability alone is insufficient. Compare returned repo identity with origin, and retain `default_branch` for base selection and `html_url` for commit links (`<html_url>/commit/<full-sha>`). With `gh auth status --json`, zero exit status does not prove valid authentication: inspect the result as well.

## Exhaustive selection and context

The familiar filter is:

```bash
gh issue list --repo "$issue_repo" --author '@me' --label agent --state open --search '-label:human'
```

`issue list` defaults to a limit of 30. Do not treat it, a larger arbitrary `--limit`, or capped search output as exhaustive. Prefer the non-search REST collection through gh for complete default selection:

```bash
gh api --hostname "$issue_host" --method GET --paginate --slurp \
  "repos/$issue_path/issues" \
  -f state=open -f creator="$issue_user" -f labels=agent -f per_page=100
```

Flatten the page arrays structurally. Exclude objects with `pull_request` and any issue carrying `human`; verify author, open state, and `agent` on retained records. Preserve explicit user overrides when building filters. A pagination error means selection is incomplete: do not claim exhaustion.

For each selected issue, read the full object and every comment page:

```bash
gh api --hostname "$issue_host" "repos/$issue_path/issues/$issue_id"
gh api --hostname "$issue_host" --paginate --slurp \
  "repos/$issue_path/issues/$issue_id/comments?per_page=100"
```

Do not assume a preview or a nested `comments` array is complete. Inspect linked discussions/dependency context relevant to intent using gh, exhausting their collections too.

## Comments and label deltas

Check `gh issue comment --help`, `gh issue edit --help`, and `gh label create --help`. Put the exact comment in a temporary UTF-8 file; use `--body-file` to preserve newlines safely.

```bash
gh issue comment "$issue_id" --repo "$issue_repo" --body-file "$comment_file"
gh issue edit "$issue_id" --repo "$issue_repo" --add-label human --remove-label agent
```

For a real blocker use a reason comment and `--add-label blocked`, without a success handoff. To remove this run's resolved blocker use `--remove-label blocked`. These are deltas; never replace unrelated labels.

Inspect required labels through `gh api --hostname "$issue_host" --paginate "repos/$issue_path/labels?per_page=100"`. If missing and authorized, create with `gh label create <name> --repo "$issue_repo" --description <purpose>`. Do not use `--force` on existing definitions. Re-read the issue plus all comment pages to verify mutation results and reconcile retries. Do not use close/reopen commands as part of normal handoff.
