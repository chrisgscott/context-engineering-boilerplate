# Context Engineering Boilerplate - Global Installation Script for Windows
# This installs the /init-project command globally for use in any directory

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
Write-Host "║     Context Engineering Boilerplate Installer           ║" -ForegroundColor Blue
Write-Host "║     Making /init-project available everywhere           ║" -ForegroundColor Blue
Write-Host "╚══════════════════════════════════════════════════════════╝" -ForegroundColor Blue
Write-Host ""

# Check if Claude Code is installed
try {
    $claudeVersion = claude --version 2>$null
    Write-Host "✓ Claude Code detected" -ForegroundColor Green
} catch {
    Write-Host "❌ Claude Code is not installed" -ForegroundColor Red
    Write-Host ""
    Write-Host "Please install Claude Code first:"
    Write-Host "npm install -g @anthropic-ai/claude-code"
    exit 1
}

# Determine installation directory
$CLAUDE_DIR = "$env:USERPROFILE\.claude"
$COMMANDS_DIR = "$CLAUDE_DIR\commands"
$BACKUP_DIR = "$CLAUDE_DIR\commands.backup.$(Get-Date -Format 'yyyyMMdd_HHmmss')"

# Create directories if they don't exist
Write-Host "📁 Setting up directories..." -ForegroundColor Yellow
New-Item -ItemType Directory -Path $COMMANDS_DIR -Force | Out-Null

# Backup existing commands if any exist
if (Test-Path $COMMANDS_DIR\*.md) {
    Write-Host "📦 Backing up existing commands to $BACKUP_DIR" -ForegroundColor Yellow
    New-Item -ItemType Directory -Path $BACKUP_DIR -Force | Out-Null
    Copy-Item -Path "$COMMANDS_DIR\*" -Destination $BACKUP_DIR -Recurse -Force
}

# Get the directory where this script is located
$SCRIPT_DIR = Split-Path -Parent $MyInvocation.MyCommand.Path

# Install core commands
Write-Host "📥 Installing global commands..." -ForegroundColor Yellow

# Copy init-project commands
$sourceFiles = @(
    ".claude\commands\init-project.md",
    ".claude\commands\init-project-flow.md",
    ".claude\commands\init-project-automation.md",
    ".claude\commands\init-project-templates.md",
    ".claude\commands\generate-prp.md",
    ".claude\commands\execute-prp.md",
    ".claude\commands\quality-gate.md",
    ".claude\commands\primer.md"
)

foreach ($file in $sourceFiles) {
    $sourcePath = Join-Path $SCRIPT_DIR $file
    if (Test-Path $sourcePath) {
        $fileName = Split-Path -Leaf $sourcePath
        Copy-Item -Path $sourcePath -Destination "$COMMANDS_DIR\$fileName" -Force
    }
}

Write-Host "✓ Commands installed to $COMMANDS_DIR" -ForegroundColor Green

# Create a reference directory for templates and examples
$REFERENCE_DIR = "$CLAUDE_DIR\context-boilerplate"
Write-Host "📚 Installing reference templates..." -ForegroundColor Yellow

# Remove old reference if it exists
if (Test-Path $REFERENCE_DIR) {
    Remove-Item -Path $REFERENCE_DIR -Recurse -Force
}

# Copy essential directories for reference
New-Item -ItemType Directory -Path $REFERENCE_DIR -Force | Out-Null

$referenceDirs = @(
    "templates",
    "stacks",
    "examples",
    "docs"
)

foreach ($dir in $referenceDirs) {
    $sourcePath = Join-Path $SCRIPT_DIR $dir
    if (Test-Path $sourcePath) {
        Copy-Item -Path $sourcePath -Destination "$REFERENCE_DIR\$dir" -Recurse -Force
    }
}

# Copy agent and hook directories
$agentsSource = Join-Path $SCRIPT_DIR ".claude\agents"
$hooksSource = Join-Path $SCRIPT_DIR ".claude\hooks"

if (Test-Path $agentsSource) {
    Copy-Item -Path $agentsSource -Destination "$REFERENCE_DIR\agents" -Recurse -Force
}

if (Test-Path $hooksSource) {
    Copy-Item -Path $hooksSource -Destination "$REFERENCE_DIR\hooks" -Recurse -Force
}

Write-Host "✓ Reference templates installed" -ForegroundColor Green

# Create a simple test
Write-Host "🧪 Testing installation..." -ForegroundColor Yellow

# Check if init-project exists
if (Test-Path "$COMMANDS_DIR\init-project.md") {
    Write-Host "✓ /init-project command is ready" -ForegroundColor Green
} else {
    Write-Host "❌ Installation verification failed" -ForegroundColor Red
    exit 1
}

# Installation complete
Write-Host ""
Write-Host "╔══════════════════════════════════════════════════════════╗" -ForegroundColor Green
Write-Host "║            Installation Successful! 🎉                   ║" -ForegroundColor Green
Write-Host "╚══════════════════════════════════════════════════════════╝" -ForegroundColor Green
Write-Host ""
Write-Host "Installed Commands:" -ForegroundColor Blue
Write-Host "  • /init-project     - Initialize new project with context engineering"
Write-Host "  • /generate-prp     - Generate Product Requirements Prompt"
Write-Host "  • /execute-prp      - Execute a PRP with validation"
Write-Host "  • /quality-gate     - Run quality validation checks"
Write-Host "  • /primer          - Analyze codebase structure"
Write-Host ""
Write-Host "How to use:" -ForegroundColor Blue
Write-Host "  1. Create a new directory:  " -NoNewline
Write-Host "mkdir my-project; cd my-project" -ForegroundColor Yellow
Write-Host "  2. Start Claude Code:        " -NoNewline
Write-Host "claude" -ForegroundColor Yellow
Write-Host "  3. Initialize project:       " -NoNewline
Write-Host "/init-project" -ForegroundColor Yellow
Write-Host ""
Write-Host "Files installed to:" -ForegroundColor Blue
Write-Host "  • Commands:   $COMMANDS_DIR"
Write-Host "  • Templates:  $REFERENCE_DIR"
if (Test-Path $BACKUP_DIR) {
    Write-Host "  • Backup:     $BACKUP_DIR"
}
Write-Host ""
Write-Host "Ready to build something amazing! 🚀" -ForegroundColor Green