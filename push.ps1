# 用法: push.cmd  —— 提交并推送所有改动，GitHub Actions 自动构建发布
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

# 同步写作区文章（源头在 ..\posts）到 Hexo
$srcDir = Join-Path (Split-Path -Parent $PSScriptRoot) "posts"
if (Test-Path $srcDir) {
    Copy-Item (Join-Path $srcDir "*.md") (Join-Path $PSScriptRoot "source\_posts\") -Force
    Write-Host "已从 skill\posts 同步文章到 source\_posts"
}

git add -A
$staged = git diff --cached --name-only
if (-not $staged) {
    Write-Host "没有需要发布的改动。"
    exit 0
}
git commit -m ("blog: update " + (Get-Date -Format "yyyy-MM-dd HH:mm"))
git push origin main
Write-Host ""
Write-Host "已推送。1-2 分钟后上线: https://j421th.github.io"
Write-Host "（可用浏览器打开 https://github.com/j421th/j421th.github.io/actions 看构建进度）"
