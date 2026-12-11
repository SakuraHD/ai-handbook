#!/usr/bin/env bash
# 安装 YG 交接手册：skill 包 + 全局规则块
set -e
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE="$HOME"
BEGIN='<!-- YG-HANDBOOK:BEGIN -->'
END='<!-- YG-HANDBOOK:END -->'

for h in .claude .agents .codex; do
  [ -d "$BASE/$h" ] || continue
  T="$BASE/$h/skills/yg-handbook"
  mkdir -p "$T"
  cp "$SRC"/*.md "$T"/ 2>/dev/null || true
  [ -f "$SRC/.gitattributes" ] && cp "$SRC/.gitattributes" "$T"/
  echo "已装 skill: $T"
done

for f in "$BASE/.claude/CLAUDE.md" "$BASE/.codex/AGENTS.md" "$BASE/.gemini/GEMINI.md" "$BASE/.agents/AGENTS.md"; do
  d="$(dirname "$f")"
  [ -d "$d" ] || continue
  if [ -f "$f" ] && grep -qF "$BEGIN" "$f"; then
    python3 - "$f" "$SRC/RULES.md" <<'PY'
import sys
f, b = sys.argv[1], sys.argv[2]
s = open(f, encoding='utf-8').read()
blk = open(b, encoding='utf-8').read().rstrip('
')
i, j = s.find('<!-- YG-HANDBOOK:BEGIN -->'), s.find('<!-- YG-HANDBOOK:END -->')
s = s[:i] + blk + s[j+len('<!-- YG-HANDBOOK:END -->'):]
open(f, 'w', encoding='utf-8', newline='
').write(s)
PY
  else
    printf '
%s
' "$(cat "$SRC/RULES.md")" >> "$f"
  fi
  echo "已写规则: $f"
done

echo ''
echo '重启对应的 agent 后生效。Cursor 的 User Rules 存在数据库里，需要手动粘 RULES.md 的内容。'
