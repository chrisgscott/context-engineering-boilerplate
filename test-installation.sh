#!/bin/bash

# Context Engineering Boilerplate - Installation Test Script
# Verifies that all components are properly installed and working

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Test results tracking
TESTS_PASSED=0
TESTS_FAILED=0
FAILED_TESTS=()

# Banner
echo -e "${BLUE}"
echo "╔══════════════════════════════════════════════════════════╗"
echo "║     Context Engineering Boilerplate Test Suite          ║"
echo "║     Verifying installation and functionality            ║"
echo "╚══════════════════════════════════════════════════════════╝"
echo -e "${NC}"

# Test function
run_test() {
    local test_name=$1
    local test_command=$2
    
    echo -n "Testing: $test_name... "
    
    if eval $test_command &> /dev/null; then
        echo -e "${GREEN}✓ PASSED${NC}"
        ((TESTS_PASSED++))
        return 0
    else
        echo -e "${RED}✗ FAILED${NC}"
        ((TESTS_FAILED++))
        FAILED_TESTS+=("$test_name")
        return 1
    fi
}

# Test Claude Code installation
echo -e "${YELLOW}🔍 Testing Prerequisites...${NC}"
run_test "Claude Code is installed" "command -v claude"

# Test directories
echo -e "\n${YELLOW}📁 Testing Directory Structure...${NC}"
CLAUDE_DIR="$HOME/.claude"
COMMANDS_DIR="$CLAUDE_DIR/commands"
REFERENCE_DIR="$CLAUDE_DIR/context-boilerplate"

run_test "Claude directory exists" "[ -d '$CLAUDE_DIR' ]"
run_test "Commands directory exists" "[ -d '$COMMANDS_DIR' ]"

# Test command files
echo -e "\n${YELLOW}📝 Testing Command Files...${NC}"
REQUIRED_COMMANDS=(
    "init-project.md"
    "generate-prp.md"
    "execute-prp.md"
    "quality-gate.md"
    "primer.md"
)

for cmd in "${REQUIRED_COMMANDS[@]}"; do
    run_test "Command $cmd exists" "[ -f '$COMMANDS_DIR/$cmd' ]"
done

# Test reference files
echo -e "\n${YELLOW}📚 Testing Reference Files...${NC}"
if [ -d "$REFERENCE_DIR" ]; then
    run_test "Templates directory exists" "[ -d '$REFERENCE_DIR/templates' ]"
    run_test "Stacks directory exists" "[ -d '$REFERENCE_DIR/stacks' ]"
    run_test "Examples directory exists" "[ -d '$REFERENCE_DIR/examples' ]"
else
    echo -e "${YELLOW}ℹ️  Reference directory not found (optional)${NC}"
fi

# Test command content validity
echo -e "\n${YELLOW}✅ Testing Command Validity...${NC}"
for cmd in "${REQUIRED_COMMANDS[@]}"; do
    run_test "$cmd has content" "[ -s '$COMMANDS_DIR/$cmd' ]"
    run_test "$cmd is readable" "[ -r '$COMMANDS_DIR/$cmd' ]"
done

# Test template files in repo
echo -e "\n${YELLOW}🎨 Testing Source Templates...${NC}"
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

run_test "CLAUDE.md template exists" "[ -f '$SCRIPT_DIR/templates/CLAUDE.md.template' ]"
run_test "INITIAL.md template exists" "[ -f '$SCRIPT_DIR/templates/INITIAL.md.template' ]"
run_test "PRP.md template exists" "[ -f '$SCRIPT_DIR/templates/PRP.md.template' ]"

# Test stack files
echo -e "\n${YELLOW}🔧 Testing Stack Files...${NC}"
run_test "NextJS stack exists" "[ -d '$SCRIPT_DIR/stacks/nextjs-supabase' ]"
run_test "Stack examples exist" "[ -d '$SCRIPT_DIR/stacks/nextjs-supabase/examples' ]"

# Advanced tests (if in test project)
echo -e "\n${YELLOW}🚀 Advanced Tests (Optional)...${NC}"
TEST_PROJECT_DIR="/tmp/test-context-eng-$$"

echo -e "${BLUE}Creating test project at $TEST_PROJECT_DIR${NC}"
mkdir -p "$TEST_PROJECT_DIR"
cd "$TEST_PROJECT_DIR"

# Test if commands would be accessible
if command -v claude &> /dev/null; then
    echo -e "${GREEN}✓${NC} Claude Code is available for testing"
    
    # Create a mock test to verify command structure
    if [ -f "$COMMANDS_DIR/init-project.md" ]; then
        # Check if init-project has the required structure
        if grep -q "## Command Execution" "$COMMANDS_DIR/init-project.md"; then
            echo -e "${GREEN}✓${NC} init-project command has correct structure"
            ((TESTS_PASSED++))
        else
            echo -e "${RED}✗${NC} init-project command structure invalid"
            ((TESTS_FAILED++))
            FAILED_TESTS+=("init-project structure")
        fi
    fi
else
    echo -e "${YELLOW}⚠️${NC} Claude Code not running - skipping runtime tests"
fi

# Cleanup test directory
cd - > /dev/null
rm -rf "$TEST_PROJECT_DIR"

# Summary
echo -e "\n${BLUE}════════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}                    Test Results Summary                     ${NC}"
echo -e "${BLUE}════════════════════════════════════════════════════════════${NC}"

echo -e "\nTests Passed: ${GREEN}$TESTS_PASSED${NC}"
echo -e "Tests Failed: ${RED}$TESTS_FAILED${NC}"

if [ ${#FAILED_TESTS[@]} -gt 0 ]; then
    echo -e "\n${RED}Failed Tests:${NC}"
    for test in "${FAILED_TESTS[@]}"; do
        echo -e "  ${RED}✗${NC} $test"
    done
    
    echo -e "\n${YELLOW}Troubleshooting Tips:${NC}"
    echo "1. Run ./install.sh to install missing components"
    echo "2. Ensure Claude Code is installed: npm install -g @anthropic-ai/claude-code"
    echo "3. Check permissions on ~/.claude directory"
    echo "4. Try running with: bash -x test-installation.sh for debug output"
    
    exit 1
else
    echo -e "\n${GREEN}╔══════════════════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║         All Tests Passed! Installation Verified ✅       ║${NC}"
    echo -e "${GREEN}╚══════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "${GREEN}Your Context Engineering Boilerplate is ready to use!${NC}"
    echo -e "Start a new project with: ${YELLOW}claude${NC} then ${YELLOW}/init-project${NC}"
fi