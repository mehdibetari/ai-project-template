#!/bin/sh
# SessionStart hook (Claude Code): sync the repo and show its state to the agent.
# Never blocks the session: any failure is reported as text.
cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || exit 0
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || exit 0

echo "## Git sync (automatic, session start)"
if git remote get-url origin >/dev/null 2>&1; then
  if out=$(git pull --rebase --autostash 2>&1); then
    echo "pull: OK — $(echo "$out" | tail -1)"
  else
    echo "pull: FAILED — tell the user and resolve before working:"
    echo "$out" | tail -5
  fi
else
  echo "no remote 'origin' configured"
fi
echo "branch: $(git branch --show-current) | last commit: $(git log -1 --format='%h %s (%cr)' 2>/dev/null)"
changes=$(git status --porcelain | wc -l | tr -d ' ')
[ "$changes" != "0" ] && echo "uncommitted changes: $changes file(s)"
grep -q 'status: uninitialized' docs/PROJECT.md 2>/dev/null && echo "PROJECT NOT INITIALIZED → AGENTS.md §2"
exit 0
