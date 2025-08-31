#!/bin/bash

# Post-PRP Test Runner
# Automatically runs tests after PRP execution
# Ensures quality gates are met

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${YELLOW}🔍 Running Post-PRP Quality Checks...${NC}"

# Detect test command based on project type
if [ -f "package.json" ]; then
    TEST_CMD="npm test"
    LINT_CMD="npm run lint"
elif [ -f "requirements.txt" ] || [ -f "pyproject.toml" ]; then
    TEST_CMD="pytest"
    LINT_CMD="pylint ."
elif [ -f "go.mod" ]; then
    TEST_CMD="go test ./..."
    LINT_CMD="golint ./..."
elif [ -f "Cargo.toml" ]; then
    TEST_CMD="cargo test"
    LINT_CMD="cargo clippy"
else
    echo -e "${YELLOW}⚠️  Could not detect project type for testing${NC}"
    exit 0
fi

# Run tests
echo -e "${YELLOW}Running tests: $TEST_CMD${NC}"
if $TEST_CMD; then
    echo -e "${GREEN}✅ All tests passed!${NC}"
else
    echo -e "${RED}❌ Tests failed! Please fix before proceeding.${NC}"
    exit 1
fi

# Run linting if available
if command -v ${LINT_CMD%% *} &> /dev/null; then
    echo -e "${YELLOW}Running linter: $LINT_CMD${NC}"
    if $LINT_CMD; then
        echo -e "${GREEN}✅ Linting passed!${NC}"
    else
        echo -e "${YELLOW}⚠️  Linting issues found. Consider fixing them.${NC}"
    fi
fi

echo -e "${GREEN}🎉 Post-PRP validation complete!${NC}"
exit 0