#!/bin/bash

# Context Engineering Boilerplate - Project Bootstrapper
# Sets up an AI-ready project with Claude Code context engineering patterns

set -e

echo "🎯 Context Engineering Boilerplate - AI-Ready Project Setup"
echo "==========================================================="
echo ""

# Get project name
read -p "📁 Project name: " PROJECT_NAME
if [ -z "$PROJECT_NAME" ]; then
    echo "❌ Project name is required"
    exit 1
fi

# Get project type
echo ""
echo "Select project type:"
echo "1) Next.js + Supabase (Full Stack)"
echo "2) Python"
echo "3) TypeScript/Node.js"
echo "4) Go"
echo "5) Rust"
echo "6) General/Other"
read -p "Choice (1-6): " PROJECT_TYPE

case $PROJECT_TYPE in
    1) 
        STACK="nextjs-supabase"
        echo ""
        echo "🚀 Creating Next.js + Supabase project..."
        npx create-next-app@latest "$PROJECT_NAME" -e with-supabase --typescript --tailwind --app --no-src-dir --import-alias "@/*"
        cd "$PROJECT_NAME"
        
        # Add ShadCN/UI
        echo "📦 Installing ShadCN/UI..."
        npx shadcn-ui@latest init -y
        
        # Add common components
        echo "🎨 Adding common ShadCN/UI components..."
        npx shadcn-ui@latest add button card form input label alert dropdown-menu avatar badge dialog sheet tabs toast
        ;;
    2) 
        STACK="python"
        mkdir -p "$PROJECT_NAME"
        cd "$PROJECT_NAME"
        ;;
    3) 
        STACK="typescript"
        mkdir -p "$PROJECT_NAME"
        cd "$PROJECT_NAME"
        ;;
    4) 
        STACK="go"
        mkdir -p "$PROJECT_NAME"
        cd "$PROJECT_NAME"
        ;;
    5) 
        STACK="rust"
        mkdir -p "$PROJECT_NAME"
        cd "$PROJECT_NAME"
        ;;
    6) 
        STACK="general"
        mkdir -p "$PROJECT_NAME"
        cd "$PROJECT_NAME"
        ;;
    *) 
        STACK="general"
        mkdir -p "$PROJECT_NAME"
        cd "$PROJECT_NAME"
        ;;
esac

echo ""
echo "📂 Creating project structure..."

# Create directory structure
mkdir -p .claude/commands
mkdir -p .claude/agents
mkdir -p .claude/hooks
mkdir -p .claude/logs
mkdir -p PRPs
mkdir -p examples
mkdir -p docs

# Create .gitignore
cat > .gitignore << 'EOF'
# Claude Code local files
.claude/settings.local.json
.claude/logs/
CLAUDE.local.md

# IDE
.vscode/
.idea/

# OS
.DS_Store
Thumbs.db

# Dependencies
node_modules/
venv/
__pycache__/
*.pyc
target/
vendor/
EOF

echo "✅ Project structure created"
echo ""
echo "🤖 Initializing Claude Code context files..."

# Signal that Claude Code should take over
cat > SETUP_INSTRUCTIONS.md << 'EOF'
# Context Engineering Setup Instructions

This project has been initialized with the Context Engineering Boilerplate.
Run the following command in Claude Code to complete the setup:

```
/setup-context
```

This will:
1. Generate your CLAUDE.md with project-specific context
2. Create INITIAL.md template for your first feature
3. Set up default slash commands
4. Configure subagents and hooks
5. Initialize permissions

After setup, you can:
- Use `/generate-prp` to create implementation blueprints
- Use `/execute-prp` to implement features
- Use `/primer` to analyze your codebase
- Use `/quality-gate` to validate your code
EOF

echo "✅ Basic structure created!"
echo ""
echo "Next steps:"
echo "1. cd $PROJECT_NAME"
echo "2. claude"
echo "3. Run: /setup-context"
echo ""
echo "This will complete the AI-ready project setup with Claude Code."