#requires -version 5.1
# 安装 YG 交接手册：skill 包 + 全局规则块
# 用法：powershell -ExecutionPolicy Bypass -File install.ps1
$ErrorActionPreference = 'Stop'
$src = Split-Path -Parent $MyInvocation.MyCommand.Path
$Base = $env:USERPROFILE
if (-not $Base) { $Base = $env:HOME }

$rulePath = Join-Path $src 'RULES.md'
$block = [System.IO.File]::ReadAllText($rulePath, [System.Text.Encoding]::UTF8)
$block = $block.TrimEnd()
$begin = '<!-- YG-HANDBOOK:BEGIN -->'
$end   = '<!-- YG-HANDBOOK:END -->'

# ---------- 1. 装 skill 包 ----------
$installed = @()
foreach ($h in @('.claude', '.agents', '.codex')) {
  $root = Join-Path $Base $h
  if (-not (Test-Path $root)) { continue }
  $skillsDir = Join-Path $root 'skills'
  if (-not (Test-Path $skillsDir)) { New-Item -ItemType Directory -Path $skillsDir | Out-Null }
  $target = Join-Path $skillsDir 'yg-handbook'
  if (-not (Test-Path $target)) { New-Item -ItemType Directory -Path $target | Out-Null }
  Get-ChildItem -Path $src -File | Where-Object { $_.Name -like '*.md' -or $_.Name -eq '.gitattributes' } | ForEach-Object {
    Copy-Item -Path $_.FullName -Destination (Join-Path $target $_.Name) -Force
  }
  $installed += $target
}

# ---------- 2. 写全局规则块 ----------
$ruleFiles = @(
  (Join-Path $Base '.claude\CLAUDE.md'),
  (Join-Path $Base '.codex\AGENTS.md'),
  (Join-Path $Base '.gemini\GEMINI.md'),
  (Join-Path $Base '.agents\AGENTS.md')
)
$written = @()
foreach ($f in $ruleFiles) {
  $dir = Split-Path -Parent $f
  if (-not (Test-Path $dir)) { continue }
  $content = ''
  if (Test-Path $f) { $content = [System.IO.File]::ReadAllText($f) }
  $i = $content.IndexOf($begin)
  $j = $content.IndexOf($end)
  if ($i -ge 0 -and $j -gt $i) {
    $content = $content.Substring(0, $i) + $block + $content.Substring($j + $end.Length)
  } else {
    $content = $content.TrimEnd() + "`r`n`r`n" + $block + "`r`n"
  }
  $enc = New-Object System.Text.UTF8Encoding($false)
  [System.IO.File]::WriteAllText($f, $content, $enc)
  $written += $f
}

# ---------- 3. 汇报 ----------
Write-Host ''
Write-Host '已装 skill 包：'
if ($installed.Count -eq 0) { Write-Host '  (没找到 .claude / .agents / .codex 目录，跳过)' }
$installed | ForEach-Object { Write-Host "  $_" }
Write-Host '已写全局规则：'
if ($written.Count -eq 0) { Write-Host '  (没找到可写的全局配置文件，跳过)' }
$written | ForEach-Object { Write-Host "  $_" }
Write-Host ''
Write-Host '重启对应 agent 后生效。'
Write-Host 'Cursor 的 User Rules 存在数据库里，需要手动把 RULES.md 的内容粘进 Settings > Rules。'
