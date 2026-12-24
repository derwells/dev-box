#!/usr/bin/env bash
# setup.sh keeps agent-shared files a machine already has and adds missing ones.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
H=$(mktemp -d); trap 'rm -rf "$H"' EXIT
PAYLOAD="$root/files"
block=$(sed -n '/^mkdir -p "\$H\/.config\/agent-shared\/instructions"/,/^done$/p' "$root/setup.sh")
[ -n "$block" ]
mkdir -p "$H/.config/agent-shared/instructions" "$H/.config/agent-shared/skills/model-check"
for f in sync.py instructions/common.md skills/model-check/SKILL.md; do echo newer >"$H/.config/agent-shared/$f"; done
eval "$block"
for f in sync.py instructions/common.md skills/model-check/SKILL.md; do
  [ "$(cat "$H/.config/agent-shared/$f")" = newer ] || { echo "$f was replaced"; exit 1; }
done
cmp "$PAYLOAD/agent-shared/instructions/codex.md" "$H/.config/agent-shared/instructions/codex.md"
rm "$H/.config/agent-shared/sync.py"; eval "$block"
[ -x "$H/.config/agent-shared/sync.py" ]
echo "Existing agent-shared files are kept and missing ones are added"
