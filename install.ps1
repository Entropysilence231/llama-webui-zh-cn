# =============================================================================
#  Windows 一键生成简体中文 WebUI（镜像英文原版 -> 生成 webui-zh\）
#  等价于 Linux 下的 ./install.sh
#
#  用法:
#    1) 先让 llama-server 以英文界面运行（不要带 --path）
#    2) .\install.ps1
#    3) 重启 llama-server，加上  --path "<本目录>\webui-zh"
#
#  可选环境变量:
#    $env:BASE_URL = "http://127.0.0.1:8081"   # 服务不在默认 8080 时
#    $env:WEBUI_EN / $env:WEBUI_ZH              # 自定义输入/输出目录
#
#  要求: Python 3（python 在 PATH 中）
# =============================================================================
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location -LiteralPath $here

if (-not $env:BASE_URL) { $env:BASE_URL = 'http://127.0.0.1:8080' }
if (-not $env:NO_PROXY) { $env:NO_PROXY = '127.0.0.1,localhost' }
if (-not $env:PYTHONIOENCODING) { $env:PYTHONIOENCODING = 'utf-8' }

$python = Get-Command python -ErrorAction SilentlyContinue
if (-not $python) {
    Write-Host '[ERROR] Python not found in PATH. Install Python 3 and retry.' -ForegroundColor Red
    exit 1
}

Write-Host "[1/2] Mirroring English UI from $($env:BASE_URL) ..."
& python scripts\mirror_en.py
if ($LASTEXITCODE -ne 0) {
    Write-Host '[ERROR] mirror_en.py failed. Is llama-server running in ENGLISH mode (without --path)?' -ForegroundColor Red
    exit 1
}

Write-Host '[2/2] Generating webui-zh\ ...'
& python scripts\apply_zh.py
if ($LASTEXITCODE -ne 0) {
    Write-Host '[ERROR] apply_zh.py failed.' -ForegroundColor Red
    exit 1
}

Write-Host ''
Write-Host 'Done. Restart llama-server with:'
Write-Host "  --path `"$here\webui-zh`""
