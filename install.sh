#!/bin/bash

# Context Engineering Boilerplate - Global Installation Script
# This installs the /init-project command globally for use in any directory

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Banner
echo -e "${BLUE}"
echo "╔══════════════════════════════════════════════════════════╗"
echo "║     Context Engineering Boilerplate Installer           ║"
echo "║     Making /init-project available everywhere           ║"
echo "╚══════════════════════════════════════════════════════════╝"
echo -e "${NC}"

# Check if Claude Code is installed
if ! command -v claude &> /dev/null; then
    echo -e "${RED}❌ Claude Code is not installed${NC}"
    echo ""
    echo "Please install Claude Code first:"
    echo "npm install -g @anthropic-ai/claude-code"
    exit 1
fi

echo -e "${GREEN}✓${NC} Claude Code detected"

# Determine installation directory
CLAUDE_DIR="$HOME/.claude"
COMMANDS_DIR="$CLAUDE_DIR/commands"
BACKUP_DIR="$CLAUDE_DIR/commands.backup.$(date +%Y%m%d_%H%M%S)"

# Create directories if they don't exist
echo -e "${YELLOW}📁 Setting up directories...${NC}"
mkdir -p "$COMMANDS_DIR"

# Backup existing commands if any exist
if [ "$(ls -A $COMMANDS_DIR 2>/dev/null)" ]; then
    echo -e "${YELLOW}📦 Backing up existing commands to $BACKUP_DIR${NC}"
    mkdir -p "$BACKUP_DIR"
    cp -r "$COMMANDS_DIR"/* "$BACKUP_DIR"/ 2>/dev/null || true
fi

# Get the directory where this script is located
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

# Install core commands
echo -e "${YELLOW}📥 Installing global commands...${NC}"

# Copy init-project commands
cp "$SCRIPT_DIR/.claude/commands/init-project.md" "$COMMANDS_DIR/" 2>/dev/null || {
    echo -e "${RED}❌ Could not find init-project.md${NC}"
    exit 1
}

cp "$SCRIPT_DIR/.claude/commands/init-project-flow.md" "$COMMANDS_DIR/" 2>/dev/null || true
cp "$SCRIPT_DIR/.claude/commands/init-project-automation.md" "$COMMANDS_DIR/" 2>/dev/null || true
cp "$SCRIPT_DIR/.claude/commands/init-project-templates.md" "$COMMANDS_DIR/" 2>/dev/null || true

# Copy other useful global commands
cp "$SCRIPT_DIR/.claude/commands/generate-prp.md" "$COMMANDS_DIR/" 2>/dev/null || true
cp "$SCRIPT_DIR/.claude/commands/execute-prp.md" "$COMMANDS_DIR/" 2>/dev/null || true
cp "$SCRIPT_DIR/.claude/commands/quality-gate.md" "$COMMANDS_DIR/" 2>/dev/null || true
cp "$SCRIPT_DIR/.claude/commands/primer.md" "$COMMANDS_DIR/" 2>/dev/null || true

echo -e "${GREEN}✓${NC} Commands installed to $COMMANDS_DIR"

# Create a reference directory for templates and examples
REFERENCE_DIR="$CLAUDE_DIR/context-boilerplate"
echo -e "${YELLOW}📚 Installing reference templates...${NC}"

# Remove old reference if it exists
rm -rf "$REFERENCE_DIR"

# Copy essential directories for reference
mkdir -p "$REFERENCE_DIR"
cp -r "$SCRIPT_DIR/templates" "$REFERENCE_DIR/" 2>/dev/null || true
cp -r "$SCRIPT_DIR/stacks" "$REFERENCE_DIR/" 2>/dev/null || true
cp -r "$SCRIPT_DIR/examples" "$REFERENCE_DIR/" 2>/dev/null || true
cp -r "$SCRIPT_DIR/docs" "$REFERENCE_DIR/" 2>/dev/null || true
cp -r "$SCRIPT_DIR/.claude/agents" "$REFERENCE_DIR/agents" 2>/dev/null || true
cp -r "$SCRIPT_DIR/.claude/hooks" "$REFERENCE_DIR/hooks" 2>/dev/null || true

echo -e "${GREEN}✓${NC} Reference templates installed"

# Create a simple test
echo -e "${YELLOW}🧪 Testing installation...${NC}"

# Check if init-project exists
if [ -f "$COMMANDS_DIR/init-project.md" ]; then
    echo -e "${GREEN}✓${NC} /init-project command is ready"
else
    echo -e "${RED}❌ Installation verification failed${NC}"
    exit 1
fi

# Installation complete
echo ""
echo -e "${GREEN}╔══════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║            Installation Successful! 🎉                   ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${BLUE}Installed Commands:${NC}"
echo "  • /init-project     - Initialize new project with context engineering"
echo "  • /generate-prp     - Generate Product Requirements Prompt"
echo "  • /execute-prp      - Execute a PRP with validation"
echo "  • /quality-gate     - Run quality validation checks"
echo "  • /primer          - Analyze codebase structure"
echo ""
echo -e "${BLUE}How to use:${NC}"
echo "  1. Create a new directory:  ${YELLOW}mkdir my-project && cd my-project${NC}"
echo "  2. Start Claude Code:        ${YELLOW}claude${NC}"
echo "  3. Initialize project:       ${YELLOW}/init-project${NC}"
echo ""
echo -e "${BLUE}Files installed to:${NC}"
echo "  • Commands:   $COMMANDS_DIR"
echo "  • Templates:  $REFERENCE_DIR"
if [ -d "$BACKUP_DIR" ]; then
    echo "  • Backup:     $BACKUP_DIR"
fi
echo ""
echo -e "${GREEN}Ready to build something amazing! 🚀${NC}"