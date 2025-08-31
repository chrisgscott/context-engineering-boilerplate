# Context Engineering Boilerplate - Uninstall Script for Windows
# Removes globally installed commands and reference files

# Set error action preference
$ErrorActionPreference = "Stop"

# Colors for output
function Write-ColorOutput($ForegroundColor) {
    $fc = $host.UI.RawUI.ForegroundColor
    $host.UI.RawUI.ForegroundColor = $ForegroundColor
    if ($args) {
        Write-Output $args
    }
    $host.UI.RawUI.ForegroundColor = $fc
}

# Banner
Write-Host ""
Write-Host "╔══════════════════════════════════════════════════════════╗" -ForegroundColor Blue
Write-Host "║     Context Engineering Boilerplate Uninstaller         ║" -ForegroundColor Blue
Write-Host "║     Removing global commands and references             ║" -ForegroundColor Blue
Write-Host "╚══════════════════════════════════════════════════════════╝" -ForegroundColor Blue
Write-Host ""

# Directories to clean
$CLAUDE_DIR = "$env:USERPROFILE\.claude"
$COMMANDS_DIR = "$CLAUDE_DIR\commands"
$REFERENCE_DIR = "$CLAUDE_DIR\context-boilerplate"

# Commands to remove
$COMMANDS_TO_REMOVE = @(
    "init-project.md",
    "init-project-flow.md",
    "init-project-automation.md",
    "init-project-templates.md",
    "generate-prp.md",
    "execute-prp.md",
    "quality-gate.md",
    "primer.md"
)

Write-Host "🗑️  Removing installed commands..." -ForegroundColor Yellow

# Remove each command file
foreach ($cmd in $COMMANDS_TO_REMOVE) {
    $cmdPath = Join-Path $COMMANDS_DIR $cmd
    if (Test-Path $cmdPath) {
        Remove-Item -Path $cmdPath -Force
        Write-Host "   ✓ Removed $cmd" -ForegroundColor Green
    }
}

# Remove reference directory
if (Test-Path $REFERENCE_DIR) {
    Write-Host "🗑️  Removing reference templates..." -ForegroundColor Yellow
    Remove-Item -Path $REFERENCE_DIR -Recurse -Force
    Write-Host "   ✓ Removed reference directory" -ForegroundColor Green
}

# Check if commands directory is now empty
if (Test-Path $COMMANDS_DIR) {
    $items = Get-ChildItem -Path $COMMANDS_DIR
    if ($items.Count -eq 0) {
        Write-Host "📁 Commands directory is empty, removing..." -ForegroundColor Yellow
        Remove-Item -Path $COMMANDS_DIR -Force
    } else {
        Write-Host "ℹ️  Other commands remain in $COMMANDS_DIR" -ForegroundColor Blue
    }
}

# Success message
Write-Host ""
Write-Host "╔══════════════════════════════════════════════════════════╗" -ForegroundColor Green
Write-Host "║            Uninstall Complete! 👋                        ║" -ForegroundColor Green
Write-Host "╚══════════════════════════════════════════════════════════╝" -ForegroundColor Green
Write-Host ""
Write-Host "Removed:" -ForegroundColor Blue
Write-Host "  • Global commands from $COMMANDS_DIR"
Write-Host "  • Reference templates from $REFERENCE_DIR"
Write-Host ""
Write-Host "The Context Engineering Boilerplate has been uninstalled."
Write-Host "You can reinstall anytime by running .\install.ps1"
Write-Host ""
Write-Host "Note: This script only removes global installations." -ForegroundColor Yellow
Write-Host "Project-specific files in your working directories remain untouched."