# Context Engineering Boilerplate

A comprehensive toolkit for setting up AI-ready projects with Claude Code using context engineering best practices.

## 🎯 What This Does

This boilerplate helps you create projects that are optimized for AI-assisted development by:

- **Setting up context files** (CLAUDE.md, INITIAL.md, PRPs) that guide AI assistants
- **Creating slash commands** for common workflows (/generate-prp, /execute-prp, /quality-gate)
- **Installing subagents** for specialized tasks (documentation, validation, code review)
- **Configuring hooks** for automated quality checks
- **Establishing patterns** that ensure consistent, high-quality code

## 🚀 Quick Start

### 1. Bootstrap a New Project

```bash
# Clone this repository
git clone https://github.com/yourusername/context-engineering-boilerplate.git
cd context-engineering-boilerplate

# Run the bootstrap script
./bootstrap.sh

# Follow the prompts:
# - Enter project name
# - Select project type (Python/TypeScript/Go/Rust/General)
# - Navigate to your new project
```

### 2. Complete Setup with Claude Code

```bash
# Navigate to your new project
cd your-project-name

# Open Claude Code
claude

# Run the setup command
/setup-context
```

This interactive command will:
- Generate a customized CLAUDE.md with your project context
- Create an INITIAL.md template for your first feature
- Set up permissions for common operations
- Install default slash commands
- Configure starter subagents
- Set up quality check hooks

## 📁 Project Structure

After setup, your project will have:

```
your-project/
├── CLAUDE.md              # Project context and rules for AI
├── INITIAL.md             # Template for feature requirements
├── PRPs/                  # Product Requirements Prompts
├── .claude/
│   ├── commands/          # Custom slash commands
│   │   ├── generate-prp.md
│   │   ├── execute-prp.md
│   │   ├── quality-gate.md
│   │   └── primer.md
│   ├── agents/            # Specialized AI subagents
│   │   ├── documentation-manager.md
│   │   ├── validation-gatekeeper.md
│   │   └── code-reviewer.md
│   ├── hooks/             # Automation scripts
│   │   ├── log-tool-usage.sh
│   │   └── post-prp-test.sh
│   └── settings.local.json  # Local permissions
├── examples/              # Code examples
└── docs/                  # Documentation

```

## 🛠️ Core Commands

### `/setup-context`
Complete interactive setup for a new project. Generates all context files based on your project needs.

### `/primer`
Analyzes your repository to understand:
- Code patterns and conventions
- Testing approaches
- API structures
- Documentation standards

### `/generate-prp INITIAL.md`
Creates a comprehensive Product Requirements Prompt from your initial requirements, including:
- Detailed implementation plan
- Code examples from your codebase
- Testing strategy
- Validation gates

### `/execute-prp PRPs/feature.md`
Implements a feature end-to-end:
1. Follows the PRP implementation plan
2. Writes code using established patterns
3. Creates comprehensive tests
4. Iterates until all tests pass
5. Updates documentation

### `/quality-gate`
Runs comprehensive quality checks:
- All tests must pass
- Linting must succeed
- Type checking (if applicable)
- Security scanning
- Documentation validation

## 🤖 Subagents

### Documentation Manager
- **Trigger:** Proactively updates docs when code changes
- **Responsibilities:** README, API docs, migration guides, changelogs

### Validation Gatekeeper
- **Trigger:** Proactively validates all code changes
- **Responsibilities:** Running tests, fixing failures, enforcing standards
- **Key Rule:** Never marks tasks complete with failing tests

### Code Reviewer
- **Trigger:** Reviews code for quality and security
- **Responsibilities:** Best practices, security issues, performance, standards

## 🔧 Customization

### Adding Custom Commands

Create a new file in `.claude/commands/`:

```markdown
# Command: my-command

Description of what this command does.

## Steps:
1. First step
2. Second step
3. Third step

$ARGUMENTS will contain any parameters passed to the command.
```

### Adding Subagents

Create a new file in `.claude/agents/`:

```markdown
---
name: my-specialist
description: "Specialist description. Proactively does X when Y happens."
tools: Read, Write, Edit
---

You are a specialist in...

## Responsibilities
1. First responsibility
2. Second responsibility
```

### Adding Hooks

1. Create a script in `.claude/hooks/`
2. Make it executable: `chmod +x script.sh`
3. Add to `.claude/settings.local.json`:

```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": ".*",
        "hooks": [
          {
            "type": "command",
            "command": ".claude/hooks/your-hook.sh"
          }
        ]
      }
    ]
  }
}
```

## 📋 Context Engineering Workflow

### 1. Define Requirements (INITIAL.md)

```markdown
## FEATURE
Build user authentication system

## EXAMPLES
- Similar auth: src/auth/existing-auth.js
- API pattern: src/api/users.js
- Validation: src/validators/user.js

## DOCUMENTATION
- JWT docs: https://github.com/auth0/node-jsonwebtoken
- Our standards: docs/api-guidelines.md

## OTHER CONSIDERATIONS
- Use existing error patterns
- Include rate limiting
```

### 2. Generate PRP

```bash
/generate-prp INITIAL.md
```

This creates a comprehensive blueprint with:
- Detailed requirements
- Implementation phases
- Code examples
- Testing strategy
- Validation gates

### 3. Execute Implementation

```bash
/execute-prp PRPs/user-auth.md
```

Claude Code will:
- Implement following the plan
- Write tests
- Fix any failures
- Update documentation
- Only complete when everything passes

### 4. Validate Quality

```bash
/quality-gate
```

Ensures:
- All tests pass
- No linting errors
- Documentation updated
- Security checks pass

## 🔑 Key Principles

### Example-Driven Development
Always provide concrete examples from your codebase. The AI will follow these patterns exactly.

### Validation Gates
No task is complete until all tests pass. The validation gatekeeper ensures this.

### Proactive Assistance
Subagents marked with "Proactively" will automatically engage when relevant.

### Context Over Prompting
Rich context files (CLAUDE.md) eliminate the need for repetitive prompting.

## 🚀 Advanced Features

### Parallel Development
Run multiple implementations of the same feature:

```bash
# Set up parallel worktrees
/prep-parallel feature-name 3

# Execute in parallel
/execute-parallel feature-name plan.md 3

# Review and merge the best
cat trees/feature-name-*/RESULTS.md
```

### GitHub Integration
Fix issues directly from GitHub:

```bash
# Authenticate first
gh auth login

# Auto-fix issues
/fix-github-issue 123
```

### Safe Experimentation
Use Dev Containers for risk-free development:

1. Open in VS Code
2. Press F1 → "Reopen in Container"
3. Run Claude Code with full permissions

## 📚 Templates

### CLAUDE.md Template
Comprehensive project context including:
- Project overview
- Coding guidelines
- Testing requirements
- Task workflow
- Style conventions

### INITIAL.md Template
Requirements template with:
- Feature description
- Code examples
- Documentation links
- Constraints
- Success criteria

### PRP Template
Implementation blueprint with:
- Detailed requirements
- Phase-by-phase plan
- Code patterns
- Testing strategy
- Validation gates

## 🤝 Contributing

Contributions are welcome! Please:

1. Follow the existing patterns
2. Add tests for new features
3. Update documentation
4. Ensure all quality gates pass

## 📄 License

MIT License - See LICENSE file for details

## 🙏 Acknowledgments

Based on context engineering principles from:
- [Claude Code Documentation](https://docs.anthropic.com/claude-code)
- [Context Engineering Best Practices](https://github.com/coleam00/context-engineering-intro)

---

**Remember:** The key to successful AI-assisted development is providing rich context, concrete examples, and comprehensive validation. This boilerplate gives you all the tools to do exactly that.