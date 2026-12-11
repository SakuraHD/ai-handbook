#!/usr/bin/env bash
# 安装 YG 交接手册：只装当前这一个 agent
# 用法：bash install.sh minimax
set -e
SRC="$(cd "$(dirname "$0")" && pwd)"
BASE="$HOME"
AGENT="$1"

case "$AGENT" in
  claude)  SKILL='.claude/skills/yg-handbook';  RULE='.claude/CLAUDE.md';  DIRP='~/.claude/skills/yg-handbook' ;;
  codex)   SKILL='.codex/skills/yg-handbook';   RULE='.codex/AGENTS.md';   DIRP='~/.codex/skills/yg-handbook' ;;
  minimax) SKILL='.minimax/skills/yg-handbook'; RULE='.minimax/AGENTS.md'; DIRP='~/.minimax/skills/yg-handbook' ;;
  agents)  SKILL='.agents/skills/yg-handbook';  RULE='.agents/AGENTS.md';  DIRP='~/.agents/skills/yg-handbook' ;;
  gemini)  SKILL='.gemini/skills/yg-handbook';  RULE='.gemini/GEMINI.md';  DIRP='~/.gemini/skills/yg-handbook' ;;
  *)
    echo '用法: bash install.sh <claude|codex|minimax|agents|gemini>'
    exit 1 ;;
esac

T="$BASE/$SKILL"
mkdir -p "$T"
cp "$SRC"/*.md "$T"/

F="$BASE/$RULE"
mkdir -p "$(dirname "$F")"
[ -f "$F" ] || : > "$F"
python3 - "$F" "$SRC/RULES.md" "$DIRP" <<'PY'
import sys
f, rules, d = sys.argv[1], sys.argv[2], sys.argv[3]
s = open(f, encoding='utf-8').read()
blk = open(rules, encoding='utf-8').read().rstrip().replace('{{SKILLDIR}}', d)
B, E = '<!-- YG-HANDBOOK:BEGIN -->', '<!-- YG-HANDBOOK:END -->'
i, j = s.find(B), s.find(E)
if i >= 0 and j > i:
    s = s[:i] + blk + s[j+len(E):]
else:
    s = s.rstrip() + '\n\n' + blk + '\n'
open(f, 'w', encoding='utf-8', newline='\n').write(s)
PY

echo 'agent : ' "$AGENT"
echo 'skill : ' "$T"
echo 'rules : ' "$F"
echo '只动了这一个 agent，重启它后生效。'
