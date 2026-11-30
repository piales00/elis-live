#!/usr/bin/env bash
# Uso: alert.sh open  <label> <título> <cuerpo>
#      alert.sh close <label> <comentario>
set -euo pipefail
action="$1"; label="$2"
gh label create "$label" --color d73a4a --description "Automatic alert from the live feed" >/dev/null 2>&1 || true
issue=$(gh issue list --label "$label" --state open --limit 1 --json number --jq '.[0].number // empty')

if [ "$action" = "open" ]; then
  title="$3"; body="$4"
  if [ -n "$issue" ]; then
    gh issue comment "$issue" --body "$body"
    echo "Alert already open (#$issue); comment added."
  else
    gh issue create --title "$title" --body "$body" --label "$label" --assignee "$GITHUB_REPOSITORY_OWNER"
  fi
elif [ "$action" = "close" ] && [ -n "$issue" ]; then
  gh issue close "$issue" --comment "$3"
  echo "Alert #$issue closed."
fi
