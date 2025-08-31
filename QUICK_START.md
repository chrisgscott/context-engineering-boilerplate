# Context Engineering Boilerplate - Quick Start Guide

## 🚀 Get Started in 60 Seconds

### 1. Install (One Time Only)
```bash
# Clone and install globally
git clone https://github.com/yourusername/context-engineering-boilerplate.git
cd context-engineering-boilerplate

# Mac/Linux
./install.sh

# Windows
./install.ps1
```

### 2. Create Your First Project
```bash
# Create a new directory anywhere
mkdir my-awesome-app
cd my-awesome-app

# Start Claude Code
claude

# Initialize with conversation
/init-project
```

### 3. Follow the Conversation
Claude will ask you:
- What you're building
- Who your users are
- What features you need

Based on your answers, it will:
- Set up the perfect tech stack
- Create all necessary files
- Generate context documentation
- Provide ready-to-execute implementation plans

## 📚 What Gets Installed

### Global Commands (Available Everywhere)
- `/init-project` - Start a new project with conversational setup
- `/generate-prp` - Create Product Requirements Prompts
- `/execute-prp` - Execute PRPs with validation
- `/quality-gate` - Run quality checks
- `/primer` - Analyze codebase structure

### Project Files Created
```
my-project/
├── CLAUDE.md           # AI context and rules
├── README.md          # Project documentation
├── PRPs/              # Implementation plans
├── .claude/           # Claude-specific config
├── components/        # UI components
├── lib/              # Core libraries
└── app/              # Application code
```

## 🎯 Example Conversations

### Building a SaaS Application
```
Claude: What are you building today?
You: A project management tool for remote teams

Claude: Great! I'll set up:
- User authentication
- Team workspaces
- Real-time collaboration
- Task management
Any specific features you need?

You: Add time tracking and invoicing

Claude: Perfect! Setting up complete SaaS stack with billing...
```

### Building an AI Application
```
Claude: What are you building today?
You: An AI chatbot that answers questions about uploaded documents

Claude: I'll configure:
- RAG with pgvector
- Document processing
- Chat interface
- OpenAI integration
Want streaming responses?

You: Yes, and multiple file formats

Claude: Adding streaming and multi-format support...
```

## 💡 Pro Tips

### 1. Be Specific About Your Vision
```
Good: "Recipe sharing platform with social features"
Better: "Recipe platform where home cooks share family recipes, with comments and ratings"
```

### 2. Mention Technical Preferences
```
"Using Stripe for payments"
"Need real-time updates"
"Planning to scale to 10k users"
```

### 3. Use Example Apps
```
"Like Notion but for recipes"
"Similar to Linear but simpler"
"Think Instagram for documents"
```

## 🛠 Common Workflows

### Start Fresh
```bash
/init-project
# Answer questions
# Get complete setup
```

### Add Features Later
```bash
/generate-prp "Add user notifications"
/execute-prp PRPs/notifications.md
```

### Validate Changes
```bash
/quality-gate
# Runs all tests and checks
```

### Understand Codebase
```bash
/primer
# Analyzes and documents structure
```

## 🔧 Troubleshooting

### Command Not Found
```bash
# Reinstall commands
cd /path/to/context-engineering-boilerplate
./install.sh
```

### Check Installation
```bash
# Verify commands exist
ls ~/.claude/commands/
```

### Reset Project
```bash
# Start over in same directory
rm -rf ./* ./.*
/init-project
```

## 📖 Learn More

- **CLAUDE.md** - Understand context engineering
- **docs/best-practices-synthesis.md** - Advanced patterns
- **examples/** - See implementation examples
- **templates/** - Explore templates

## 🎉 Ready to Build!

You now have everything needed to create AI-ready applications with context engineering. Start with `/init-project` and let Claude guide you through the perfect setup for your project.

Happy building! 🚀