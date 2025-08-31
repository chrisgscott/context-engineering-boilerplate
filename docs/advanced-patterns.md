# Advanced Patterns from PRPs-agentic-eng

Based on analysis of the PRPs-agentic-eng repository, here are additional patterns to incorporate:

## 🔒 Enhanced Hook Security Patterns

### Input Validation Template
```bash
#!/bin/bash
# From cc_hooks.md best practices

# Always quote variables
TOOL_NAME="${CLAUDE_TOOL_NAME:-unknown}"
TOOL_INPUT="${CLAUDE_TOOL_INPUT:-}"

# Validate and sanitize inputs
if [[ "$TOOL_NAME" =~ [^a-zA-Z0-9_-] ]]; then
    echo "Invalid tool name" >&2
    exit 1
fi

# Prevent path traversal
SAFE_PATH=$(realpath -m "$1" 2>/dev/null || echo "")
if [[ ! "$SAFE_PATH" =~ ^/allowed/path ]]; then
    echo "Path traversal detected" >&2
    exit 1
fi
```

### Advanced Hook Output
```json
{
  "action": "block",
  "message": "Operation blocked by security policy",
  "context": {
    "reason": "Unauthorized file access",
    "suggestion": "Use allowed directories only"
  }
}
```

## 🔧 MCP Server Integration Patterns

### Multi-Scope Configuration
```json
{
  "mcpServers": {
    "filesystem": {
      "command": "npx",
      "args": ["@modelcontextprotocol/server-filesystem"],
      "env": {
        "ALLOWED_DIRS": "${CLAUDE_PROJECT_DIR}"
      }
    },
    "supabase": {
      "command": "uvx",
      "args": ["supabase-mcp-server"],
      "env": {
        "SUPABASE_URL": "${SUPABASE_URL}",
        "SUPABASE_KEY": "${SUPABASE_ANON_KEY}"
      }
    }
  }
}
```

### OAuth Integration
```json
{
  "mcpServers": {
    "github": {
      "transport": "http",
      "oauth": {
        "authorize_url": "https://github.com/login/oauth/authorize",
        "token_url": "https://github.com/login/oauth/access_token",
        "client_id": "${GITHUB_CLIENT_ID}",
        "scope": "repo read:user"
      }
    }
  }
}
```

## 📝 Custom Command Patterns

### Namespaced Commands
```markdown
# .claude/commands/db/migrate.md
Run database migrations

## Steps:
1. Check migration status: `npx supabase migration list`
2. Apply pending migrations: `npx supabase db push`
3. Verify schema: `npx supabase db diff`

Arguments: $ARGUMENTS
```

### Dynamic MCP Commands
```markdown
# Automatically available when MCP server connected
/mcp__supabase__create-table users
/mcp__github__create-issue "Bug report"
/mcp__notion__search-pages "API docs"
```

## 🚀 Troubleshooting Patterns

### Diagnostic Command Set
```bash
# Health check
/doctor

# Report bug with context
/bug "Commands hanging after file edit"

# Reduce context size
/compact

# Reset permissions
/permissions reset

# Clear authentication
claude logout && claude login
```

### Common Issue Resolutions
```yaml
issue: "Claude Code hangs"
solutions:
  - Run /compact to reduce context
  - Restart with claude --no-cache
  - Check system resources

issue: "Permission denied"
solutions:
  - Run /permissions
  - Check file ownership
  - Verify PATH configuration

issue: "MCP server not connecting"
solutions:
  - Check server logs
  - Verify environment variables
  - Test with simple stdio server first
```

## 🎯 Subagent Design Patterns

### Single Responsibility Template
```markdown
---
name: api-validator
description: "API endpoint validator. Proactively validates all new API endpoints for security, performance, and documentation."
tools: Read, Grep
---

You are an API validation specialist.

## Single Responsibility
Validate API endpoints for:
- Security vulnerabilities
- Performance issues
- Documentation completeness

## Process
1. Check authentication
2. Validate input sanitization
3. Review rate limiting
4. Verify documentation

## Constraints
- Read-only access
- Report issues, don't fix
- Focus only on APIs
```

### Delegation Strategy
```markdown
---
name: task-orchestrator
description: "Orchestrates complex tasks. Use when multiple specialized agents are needed."
tools: Task
---

You coordinate between specialized agents.

## Delegation Rules
1. Security → security-auditor
2. Performance → performance-optimizer
3. Documentation → doc-manager
4. Testing → test-runner

Never attempt tasks yourself - always delegate.
```

## 🔐 Security Best Practices

### Permission Management
```json
{
  "allowedTools": [
    "Read",
    "Edit",
    "Bash(npm test:*)",
    "Bash(git status)",
    "Bash(git diff)"
  ],
  "blockedTools": [
    "Bash(rm -rf:*)",
    "Bash(sudo:*)",
    "Bash(curl:*)"
  ]
}
```

### Safe Development Container
```json
{
  "name": "Safe Dev Environment",
  "image": "mcr.microsoft.com/devcontainers/typescript-node:20",
  "features": {
    "ghcr.io/devcontainers/features/github-cli:1": {}
  },
  "customizations": {
    "vscode": {
      "extensions": [
        "anthropic.claude-code",
        "dbaeumer.vscode-eslint"
      ]
    }
  },
  "postCreateCommand": "npm install",
  "remoteUser": "node",
  "runArgs": ["--network=none"]
}
```

## 📊 Performance Optimization

### Context Management
```bash
# Monitor context size
claude --show-context-size

# Compact when needed
/compact

# Clear between major tasks
/clear

# Use focused subagents
/agents create focused-task-agent
```

### Efficient Tool Usage
```javascript
// Batch operations
const files = await Promise.all([
  read('file1.js'),
  read('file2.js'),
  read('file3.js')
])

// Use glob for patterns
const testFiles = await glob('**/*.test.js')

// Grep for targeted search
const imports = await grep('import.*from', '*.js')
```

## 🎨 UI Component Patterns

### Streaming Response Handler
```typescript
// From AI SDK patterns
import { useChat } from 'ai/react'

export function StreamingChat() {
  const { messages, input, handleSubmit, isLoading } = useChat({
    api: '/api/chat',
    onError: (error) => {
      console.error('Chat error:', error)
      toast.error('Failed to send message')
    }
  })
  
  return (
    <div className="flex flex-col h-full">
      <Messages messages={messages} />
      <ChatInput 
        input={input}
        onSubmit={handleSubmit}
        disabled={isLoading}
      />
    </div>
  )
}
```

## 📚 Documentation Standards

### Self-Documenting Commands
```markdown
# Command: analyze-performance
# Description: Analyzes code performance and suggests optimizations
# Usage: /analyze-performance [file-path]
# Examples:
#   /analyze-performance src/api/users.ts
#   /analyze-performance @current-file

Analyze the performance of $ARGUMENTS.

## Output Format
- Bottlenecks identified
- Optimization suggestions
- Benchmark comparisons
```

### Error Message Templates
```typescript
export const ErrorMessages = {
  AUTH_FAILED: {
    code: 'AUTH_001',
    message: 'Authentication failed',
    suggestion: 'Check your credentials and try again',
    docs: '/docs/auth-troubleshooting'
  },
  RATE_LIMITED: {
    code: 'RATE_001',
    message: 'Rate limit exceeded',
    suggestion: 'Wait 60 seconds before retrying',
    docs: '/docs/rate-limits'
  }
}
```

---

These patterns complement our existing boilerplate and provide advanced capabilities for:
- Security-first development
- Performance optimization
- Better error handling
- Enhanced automation
- Improved developer experience