# Best Practices Synthesis

A comprehensive synthesis of context engineering best practices from leading repositories.

## 🎯 Core Philosophy

### The Context Engineering Equation
```
Good Context + Clear Examples + Validation Gates = Predictable AI Output
```

### The Anti-Pattern to Avoid
- **Vibe Coding**: Giving AI vague instructions and hoping for good results
- **Solution**: Comprehensive context that makes success inevitable

## 📋 Essential Project Files

### 1. CLAUDE.md - The Project Constitution
Must include:
- **Project awareness rules** - How AI should understand your project
- **Code structure guidelines** - File organization, naming conventions
- **Testing requirements** - What must pass before completion
- **Task completion workflow** - Step-by-step process
- **Style conventions** - Code formatting, documentation standards
- **File size limits** - Max 500 lines per file (split if larger)

### 2. INITIAL.md - The Feature Request
Structure:
```markdown
## FEATURE
[Clear description of what to build]

## EXAMPLES
- Reference to similar code: `src/components/UserAuth.tsx`
- Pattern to follow: `lib/api/base-endpoint.ts`
- Test structure: `__tests__/auth.test.ts`

## DOCUMENTATION
- API docs: https://...
- Library quirks: Note about v2 vs v3 differences
- Internal standards: `docs/coding-standards.md`

## OTHER CONSIDERATIONS
- Performance: Must handle 1000 requests/second
- Security: Follow OWASP guidelines
- Edge cases: Handle offline state
```

### 3. TASK.md / TODO.md - Progress Tracking
```markdown
## Completed
- [x] Set up database schema
- [x] Create API endpoints

## In Progress
- [ ] Add authentication middleware

## Discovered During Work
- [ ] Need to add rate limiting
- [ ] Update documentation for new endpoints
```

## 🔄 The Validation Gate Pattern

### Never Mark Complete Until:
```javascript
while (!allTestsPass()) {
  identifyFailure()
  fixIssue()
  runTests()
}
// Only then mark as complete
```

### Four Levels of Validation
1. **Syntax & Style** - Linting, formatting
2. **Unit Tests** - Component/function level
3. **Integration Tests** - System interactions
4. **Domain Validation** - Business logic, performance

## 🏗️ Implementation Workflow

### Phase 1: Research & Planning
```
1. Run /primer to understand codebase
2. Study examples in examples/ directory
3. Read relevant documentation
4. Create INITIAL.md with findings
```

### Phase 2: PRP Generation
```
/generate-prp INITIAL.md
```
This creates a detailed blueprint with:
- Ordered implementation tasks
- Specific file references
- Validation commands
- Error handling strategies

### Phase 3: Execution with Validation
```
/execute-prp PRPs/feature.md
```
Executes with continuous validation:
- Tests after each change
- Fixes issues automatically
- Updates documentation
- Never proceeds with failures

## 📁 Directory Structure Best Practices

```
project/
├── .claude/
│   ├── commands/       # Custom slash commands
│   ├── agents/         # Specialized subagents
│   └── hooks/          # Automation scripts
├── examples/           # CRITICAL - Reference implementations
├── PRPs/              # Product Requirements Prompts
├── docs/              # Project documentation
├── CLAUDE.md          # Project context
├── INITIAL.md         # Current feature requirements
└── TASK.md            # Progress tracking
```

## 🎨 Code Organization Rules

### File Size Management
```python
# If file > 500 lines, split into:
models/
├── base.py          # Base classes (< 500 lines)
├── user.py          # User-specific (< 500 lines)
└── validators.py    # Validation logic (< 500 lines)
```

### Import Organization
```python
# Standard library
import os
import sys

# Third-party
import numpy as np
import pandas as pd

# Local - prefer relative imports
from .models import User
from ..utils import helpers
```

## 🤖 Subagent Specialization

### Single Responsibility Principle
Each subagent should have ONE clear job:

```yaml
---
name: api-validator
description: "Validates API endpoints. Proactively checks all new endpoints for security, performance, and documentation."
tools: Read, Grep
---

You validate APIs. Nothing else.
Focus only on:
- Security vulnerabilities
- Performance issues
- Documentation completeness
```

### Proactive Invocation
Use "Proactively" in descriptions for automatic engagement:
```yaml
description: "Documentation manager. Proactively updates docs when code changes."
```

## 🔐 Security Patterns

### Hook Security
```bash
#!/bin/bash
# Always validate inputs
TOOL_NAME="${CLAUDE_TOOL_NAME:-unknown}"

# Prevent path traversal
if [[ "$1" =~ \.\. ]]; then
  exit 1
fi

# Use absolute paths
SAFE_PATH=$(realpath -m "$1" 2>/dev/null)
```

### Permission Management
```json
{
  "allowedTools": [
    "Read",
    "Edit",
    "Bash(npm test:*)",
    "Bash(git status)"
  ],
  "blockedTools": [
    "Bash(rm -rf:*)",
    "Bash(sudo:*)"
  ]
}
```

## 📊 Quality Metrics

### Success Indicators
- **One-pass implementation rate** > 80%
- **Test coverage** > 85%
- **Documentation completeness** = 100%
- **Validation gate passes** = 100%

### PRP Quality Score
Rate each PRP on:
1. **Context Completeness** (1-10)
2. **Example Quality** (1-10)
3. **Validation Clarity** (1-10)
4. **Implementation Confidence** (1-10)

Target: All scores ≥ 8

## 🚀 Advanced Patterns

### Parallel Development
```bash
# Create multiple implementations
/prep-parallel feature-name 3

# Execute in parallel
/execute-parallel feature-name plan.md 3

# Compare and merge best
git diff feature-1..feature-2
```

### Context Injection via Hooks
```json
{
  "hooks": {
    "PreToolUse": [{
      "output": {
        "action": "add_context",
        "context": "Remember: Follow our security guidelines"
      }
    }]
  }
}
```

### MCP Server Integration
```json
{
  "mcpServers": {
    "knowledge-base": {
      "command": "uvx",
      "args": ["knowledge-server"],
      "env": {
        "KB_PATH": "${CLAUDE_PROJECT_DIR}/docs"
      }
    }
  }
}
```

## 💡 Pro Tips

### 1. Examples > Instructions
Instead of: "Make it responsive"
Use: "Follow the responsive pattern in components/Header.tsx"

### 2. Validation > Hope
Instead of: "Add tests if you can"
Use: "Tests must pass before marking complete"

### 3. Context > Prompting
Instead of: Explaining your style each time
Use: Document once in CLAUDE.md

### 4. Iteration > Perfection
Let validation gates iterate until perfect rather than trying to get it right first time.

## 🎓 Learning Path

### Beginner
1. Set up CLAUDE.md
2. Use /primer to understand code
3. Make simple changes with validation

### Intermediate
1. Create custom commands
2. Use subagents for specialization
3. Implement hooks for automation

### Advanced
1. Parallel development workflows
2. MCP server integration
3. Complex multi-agent orchestration

## 📈 Measuring Success

### Short Term (Daily)
- All tests passing
- Documentation updated
- Code review approved

### Medium Term (Weekly)
- Feature velocity increased
- Bug rate decreased
- Onboarding time reduced

### Long Term (Monthly)
- Technical debt reduced
- System complexity managed
- Team satisfaction improved

---

## The Ultimate Goal

Transform this:
```
Developer: "Add user auth"
AI: *Random implementation*
Result: 🔥 Everything breaks
```

Into this:
```
Developer: /execute-prp PRPs/user-auth.md
AI: *Follows exact patterns, validates continuously*
Result: ✅ Perfect implementation, all tests pass
```

**Remember**: Context Engineering isn't about making AI smarter - it's about making smart AI predictable and reliable through comprehensive context.