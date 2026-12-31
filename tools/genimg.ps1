# genimg.ps1 — HTML 模板渲染成 PNG 图片（信息卡 / 架构图 / 标题横幅通用）
# 用法:
#   powershell -File tools\genimg.ps1 -Tpl tools\tpl\banner.html -Out source\images\agent-pentest\banner.png -Query "seed=2026"
#   powershell -File tools\genimg.ps1 -Tpl tools\tpl\diagram3.html -Out source\images\agent-pentest\03.png -W 1840 -H 780
# 模板可用 URL 查询参数接收变量（URLSearchParams 读取），genimg.ps1 原样拼到 file:// URL 后面。

param(
    [Parameter(Mandatory = $true)][string]$Tpl,    # 模板 html 路径（相对仓库根或绝对）
    [Parameter(Mandatory = $true)][string]$Out,    # 输出 png 路径（相对仓库根或绝对）
    [int]$W = 1840,                                # 画布宽
    [int]$H = 520,                                 # 画布高
    [string]$Query = ""                            # 附加查询串，例: "seed=7&a1=4ad6a8"
)

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot   # 仓库根 = tools/ 的上一级

$tplPath = if ([IO.Path]::IsPathRooted($Tpl)) { $Tpl } else { Join-Path $repo $Tpl }
$outPath = if ([IO.Path]::IsPathRooted($Out)) { $Out } else { Join-Path $repo $Out }

if (-not (Test-Path $tplPath)) { Write-Error "template not found: $tplPath" }
$outDir = Split-Path -Parent $outPath
if (-not (Test-Path $outDir)) { New-Item -ItemType Directory -Path $outDir -Force | Out-Null }

$edgeCandidates = @(
    "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe",
    "C:\Program Files\Microsoft\Edge\Application\msedge.exe"
)
$edge = $edgeCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $edge) { Write-Error "msedge.exe not found" }

$tplUrl = ($tplPath -replace '\\', '/')
$url = "file:///$tplUrl" + $(if ($Query) { "?$Query" } else { "" })

# 先删旧输出：轮询时"文件出现且大小稳定"才代表新图写完
if (Test-Path $outPath) { Remove-Item $outPath -Force }

& $edge --headless=new --disable-gpu --window-size="$W,$H" --virtual-time-budget=5000 --screenshot="$outPath" $url 2>$null

# Edge 启动器会立即返回，截图异步落盘——轮询等文件写入稳定（最多 30s）
$deadline = (Get-Date).AddSeconds(30)
do {
    Start-Sleep -Milliseconds 800
    $size1 = if (Test-Path $outPath) { (Get-Item $outPath).Length } else { -1 }
    Start-Sleep -Milliseconds 800
    $size2 = if (Test-Path $outPath) { (Get-Item $outPath).Length } else { -1 }
} until (($size1 -gt 0 -and $size1 -eq $size2) -or ((Get-Date) -gt $deadline))

if ((Test-Path $outPath) -and ((Get-Item $outPath).Length -gt 0)) {
    Write-Host "[ok] $outPath  ($((Get-Item $outPath).Length) bytes, ${W}x${H})"
} else {
    Write-Error "[fail] screenshot not produced: $outPath"
}
