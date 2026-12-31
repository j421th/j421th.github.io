# 用法: newpost.cmd "文章标题"  (或直接运行按提示输入标题)
param([string]$Title)
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

if (-not $Title) { $Title = Read-Host "文章标题" }

$name = Get-Date -Format "yyyy-MM-dd-HHmmss"
$file = Join-Path (Join-Path $PSScriptRoot "source\_posts") "$name.md"
$now  = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

$content = @"
---
title: $Title
date: $now
tags: []
categories: []
---

在这里开始写正文。支持 Markdown。

"@

# UTF-8 无 BOM
[System.IO.File]::WriteAllText($file, $content, (New-Object System.Text.UTF8Encoding($false)))
Write-Host "已创建: $file"

# 用 VS Code 打开，没有就用记事本（设 NO_EDITOR=1 跳过）
if ($env:NO_EDITOR -eq "1") { exit 0 }
if (Get-Command code -ErrorAction SilentlyContinue) {
    Start-Process code -ArgumentList "`"$file`""
} else {
    Start-Process notepad -ArgumentList "`"$file`""
}
