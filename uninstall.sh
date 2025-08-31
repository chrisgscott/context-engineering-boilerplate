#!/bin/bash

# Context Engineering Boilerplate - Uninstall Script
# Removes globally installed commands and reference files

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
echo "║     Context Engineering Boilerplate Uninstaller         ║"
echo "║     Removing global commands and references             ║"
echo "╚══════════════════════════════════════════════════════════╝"
echo -e "${NC}"

# Directories to clean
CLAUDE_DIR="$HOME/.claude"
COMMANDS_DIR="$CLAUDE_DIR/commands"
REFERENCE_DIR="$CLAUDE_DIR/context-boilerplate"

# Commands to remove
COMMANDS_TO_REMOVE=(
    "init-project.md"
    "init-project-flow.md"
    "init-project-automation.md"
    "init-project-templates.md"
    "generate-prp.md"
    "execute-prp.md"
    "quality-gate.md"
    "primer.md"
)

echo -e "${YELLOW}🗑️  Removing installed commands...${NC}"

# Remove each command file
for cmd in "${COMMANDS_TO_REMOVE[@]}"; do
    if [ -f "$COMMANDS_DIR/$cmd" ]; then
        rm "$COMMANDS_DIR/$cmd"
        echo -e "   ${GREEN}✓${NC} Removed $cmd"
    fi
done

# Remove reference directory
if [ -d "$REFERENCE_DIR" ]; then
    echo -e "${YELLOW}🗑️  Removing reference templates...${NC}"
    rm -rf "$REFERENCE_DIR"
    echo -e "   ${GREEN}✓${NC} Removed reference directory"
fi

# Check if commands directory is now empty
if [ -d "$COMMANDS_DIR" ]; then
    if [ -z "$(ls -A $COMMANDS_DIR)" ]; then
        echo -e "${YELLOW}📁 Commands directory is empty, removing...${NC}"
        rmdir "$COMMANDS_DIR"
    else
        echo -e "${BLUE}ℹ️  Other commands remain in $COMMANDS_DIR${NC}"
    fi
fi

# Success message
echo ""
echo -e "${GREEN}╔══════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║            Uninstall Complete! 👋                        ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${BLUE}Removed:${NC}"
echo "  • Global commands from $COMMANDS_DIR"
echo "  • Reference templates from $REFERENCE_DIR"
echo ""
echo "The Context Engineering Boilerplate has been uninstalled."
echo "You can reinstall anytime by running ./install.sh"
echo ""
echo -e "${YELLOW}Note:${NC} This script only removes global installations."
echo "Project-specific files in your working directories remain untouched."