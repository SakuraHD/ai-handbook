#requires -version 5.1
# 安装 YG 交接手册：只装当前这一个 agent，不动其他 agent 的目录
# 用法：powershell -ExecutionPolicy Bypass -File install.ps1 -Agent minimax
#   -Agent 可选：claude / codex / minimax / agents / gemini / auto（auto 靠环境变量探测）
param(
  [ValidateSet('auto','claude','codex','minimax','agents','gemini')]
  [string]$Agent = 'auto'
)
$ErrorActionPreference = 'Stop'
$src = Split-Path -Parent $MyInvocation.MyCommand.Path
$Base = if ($env:USERPROFILE) { $env:USERPROFILE } else { $env:HOME }

$map = @{
  claude  = @{ Skill = '.claude\skills\yg-handbook';  Rule = '.claude\CLAUDE.md';  Dir = '~/.claude/skills/yg-handbook' }
  codex   = @{ Skill = '.codex\skills\yg-handbook';   Rule = '.codex\AGENTS.md';   Dir = '~/.codex/skills/yg-handbook' }
  minimax = @{ Skill = '.minimax\skills\yg-handbook'; Rule = '.minimax\AGENTS.md'; Dir = '~/.minimax/skills/yg-handbook' }
  agents  = @{ Skill = '.agents\skills\yg-handbook';  Rule = '.agents\AGENTS.md';  Dir = '~/.agents/skills/yg-handbook' }
  gemini  = @{ Skill = '.gemini\skills\yg-handbook';  Rule = '.gemini\GEMINI.md';  Dir = '~/.gemini/skills/yg-handbook' }
}

if ($Agent -eq 'auto') {
  if ($env:CLAUDECODE -or $env:CLAUDE_CODE_ENTRYPOINT -or $env:CLAUDE_SESSION_ID) { $Agent = 'claude' }
  elseif ($env:CODEX_HOME -or $env:CODEX_SANDBOX) { $Agent = 'codex' }
  elseif ($env:MINIMAX_HOME -or $env:MINIMAX_CODE -or $env:MINIMAX_API_KEY) { $Agent = 'minimax' }
  elseif ($env:DSH_SESSION_ID -or $env:DSH_HOME) { $Agent = 'agents' }
}
if ($Agent -eq 'auto') {
  Write-Host '判断不出你用的是哪个 agent，请明确指定一个：'
  $map.Keys | Sort-Object | ForEach-Object { Write-Host ('  -Agent ' + $_) }
  exit 1
}

$cfg = $map[$Agent]
$skillDir = Join-Path $Base $cfg.Skill
New-Item -ItemType Directory -Path $skillDir -Force | Out-Null
Get-ChildItem -Path $src -File | Where-Object { $_.Extension -eq '.md' } | ForEach-Object {
  Copy-Item -Path $_.FullName -Destination (Join-Path $skillDir $_.Name) -Force
}

$block = [System.IO.File]::ReadAllText((Join-Path $src 'RULES.md'), [System.Text.Encoding]::UTF8).TrimEnd()
$block = $block.Replace('{{SKILLDIR}}', $cfg.Dir)

$ruleFile = Join-Path $Base $cfg.Rule
$ruleDir = Split-Path -Parent $ruleFile
if (-not (Test-Path $ruleDir)) { New-Item -ItemType Directory -Path $ruleDir -Force | Out-Null }
$content = ''
if (Test-Path $ruleFile) { $content = [System.IO.File]::ReadAllText($ruleFile) }
$begin = '<!-- YG-HANDBOOK:BEGIN -->'
$end = '<!-- YG-HANDBOOK:END -->'
$nl = [Environment]::NewLine
$i = $content.IndexOf($begin)
$j = $content.IndexOf($end)
if ($i -ge 0 -and $j -gt $i) {
  $content = $content.Substring(0, $i) + $block + $content.Substring($j + $end.Length)
} else {
  $content = $content.TrimEnd() + $nl + $nl + $block + $nl
}
$enc = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($ruleFile, $content, $enc)

Write-Host ''
Write-Host ('agent : ' + $Agent)
Write-Host ('skill : ' + $skillDir)
Write-Host ('rules : ' + $ruleFile)
Write-Host ''
Write-Host '只动了这一个 agent，其他 agent 的目录没碰。重启它后生效。'
