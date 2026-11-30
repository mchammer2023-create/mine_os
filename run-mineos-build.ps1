$ErrorActionPreference = "Stop"
Set-Location -Path $PSScriptRoot

Write-Host "=== MineOS Autonomous Builder (Claude Code) ===" -ForegroundColor Green

if (-not (Test-Path "CLAUDE.md") -or -not (Test-Path "PLAN.md")) {
    Write-Error "CLAUDE.md or PLAN.md not found in $PSScriptRoot."
    exit 1
}

if (-not (Test-Path "credetials") -and -not (Test-Path "credentials")) {
    Write-Warning "Neither 'credetials' nor 'credentials' folder was found in $PSScriptRoot."
    Write-Warning "Make sure your GitHub token folder is placed right next to CLAUDE.md before continuing."
}

if (-not (Get-Command claude -ErrorAction SilentlyContinue)) {
    Write-Error "Claude Code CLI ('claude') was not found on PATH. Install Claude Code first and re-run."
    exit 1
}

$Prompt = "Read CLAUDE.md and PLAN.md completely. Execute every phase in PLAN.md strictly in order from Phase 0 to Phase 7 without stopping for confirmation. Follow all rules in CLAUDE.md: keep every file under 150 lines, never print secrets from credetials/ or credentials/, validate every bash script with bash -n and every JSON with python -m json.tool, check off each phase in PLAN.md, and git commit + push after each phase so GitHub Actions builds the MineOS ISO automatically."

Write-Host "Launching Claude Code from Phase 0 to Phase 7..." -ForegroundColor Cyan
claude -p $Prompt --allowedTools "Bash,Read,Write,Edit,Glob,Grep"
