#!/usr/bin/env bash

# Create a ruanyf/weekly Issue through the user's authenticated GitHub CLI.
# The explicit --confirm flag is intentionally required for public submission.

set -euo pipefail

repo="ruanyf/weekly"
title=""
body_file=""
confirmed="false"
dry_run="false"

usage() {
  cat <<'EOF'
Usage:
  submit_issue.sh --title TITLE --body-file BODY.md [--repo OWNER/REPO] --confirm
  submit_issue.sh --title TITLE --body-file BODY.md [--repo OWNER/REPO] --dry-run

Options:
  --repo REPO          GitHub repository, defaults to ruanyf/weekly
  --title TITLE        Issue title
  --body-file PATH     Markdown file containing the approved Issue body
  --confirm            Allow the public Issue creation
  --dry-run            Validate inputs and print the planned command only
  --help               Show this help
EOF
}

fail() {
  printf 'Error: %s\n' "$1" >&2
  exit 1
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --repo)
      [[ $# -ge 2 ]] || fail "--repo requires a value"
      repo="$2"
      shift 2
      ;;
    --title)
      [[ $# -ge 2 ]] || fail "--title requires a value"
      title="$2"
      shift 2
      ;;
    --body-file)
      [[ $# -ge 2 ]] || fail "--body-file requires a path"
      body_file="$2"
      shift 2
      ;;
    --confirm)
      confirmed="true"
      shift
      ;;
    --dry-run)
      dry_run="true"
      shift
      ;;
    --help|-h)
      usage
      exit 0
      ;;
    *)
      fail "unknown option: $1"
      ;;
  esac
done

[[ -n "$title" ]] || fail "--title is required"
[[ -n "$body_file" ]] || fail "--body-file is required"
[[ -f "$body_file" ]] || fail "body file does not exist: $body_file"
[[ "$repo" == "ruanyf/weekly" ]] || fail "this skill only submits to ruanyf/weekly"

command -v gh >/dev/null 2>&1 || fail "gh is not installed or not on PATH"

if [[ "$dry_run" != "true" && "$confirmed" != "true" ]]; then
  fail "public submission requires --confirm after the user approves the final draft"
fi

if ! gh auth status --hostname github.com >/dev/null 2>&1; then
  fail "gh is not authenticated for github.com; run: gh auth login"
fi

if [[ "$dry_run" == "true" ]]; then
  printf 'Dry run only; no Issue was created.\n'
  printf 'Repository: %s\n' "$repo"
  printf 'Title: %s\n' "$title"
  printf 'Body file: %s\n' "$body_file"
  exit 0
fi

gh issue create \
  --repo "$repo" \
  --title "$title" \
  --body-file "$body_file"
