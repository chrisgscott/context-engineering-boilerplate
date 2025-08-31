# Context Engineering for Beginners 🚀

## What Is This All About?

Think of building software with AI like constructing a house. You wouldn't just tell workers "build me a house" and expect perfect results. Instead, you'd provide:
- 📐 Blueprints (what to build)
- 🏗️ Examples (how similar houses look)
- 📋 Standards (building codes to follow)
- ✅ Inspections (quality checks)

**Context Engineering** is exactly this - giving AI all the context it needs to build software correctly.

## The Problem We're Solving

### Without Context Engineering (Vibe Coding)
```
You: "Add user authentication"
AI: *Writes random auth code that doesn't match your project*
Result: 😱 Broken code, failed tests, wasted time
```

### With Context Engineering
```
You: "Add user authentication"
AI: *Reads your CLAUDE.md, checks examples, follows patterns*
Result: ✅ Working code that matches your project perfectly
```

## Core Concepts Explained Simply

### 1. Context Files 📁
These are instruction manuals for AI:
- **CLAUDE.md** - The project rulebook (like company coding standards)
- **INITIAL.md** - What you want built (like a feature request)
- **PRP files** - Detailed blueprints (like architectural plans)

### 2. The Construction Crew 👷
Different specialists for different jobs:
- **Primary Agent** - The project manager (Claude Code)
- **Subagents** - Specialists (documentation writer, test runner, code reviewer)
- **Hooks** - Automated inspectors (run tests after changes)

### 3. The Workflow 🔄

```mermaid
graph LR
    A[📝 Define Need] --> B[📐 Create Plan]
    B --> C[🏗️ Build Feature]
    C --> D[✅ Validate]
    D --> E[📚 Document]
    E --> F[🎉 Complete]
```

## Getting Started - Your First Project

### Step 1: Bootstrap Your Project
```bash
# Run the setup script
./bootstrap.sh

# Choose your project type:
# 1) Next.js + Supabase (recommended for beginners)
# 2) Python
# 3) Other
```

### Step 2: Open Claude Code
```bash
cd your-project
claude
```

### Step 3: Run Interactive Setup
```
/setup-context
```
Claude will ask you questions like:
- What does your project do?
- What testing framework do you use?
- What are your coding standards?

### Step 4: Create Your First Feature

#### Option A: Simple Approach
Tell Claude what you want:
```
Add a contact form that saves submissions to the database
```

#### Option B: Structured Approach (Better Results)
1. Create requirements:
```
/generate-prp "Contact form with email notifications"
```

2. Execute the plan:
```
/execute-prp PRPs/contact-form.md
```

## Key Commands Cheat Sheet

| Command | What It Does | When to Use |
|---------|--------------|-------------|
| `/setup-context` | Sets up your project | First time only |
| `/primer` | Analyzes your codebase | Before starting work |
| `/generate-prp` | Creates a detailed plan | For new features |
| `/execute-prp` | Builds the feature | After planning |
| `/quality-gate` | Runs all tests | After changes |

## Understanding PRPs (Simple Version)

PRPs are like IKEA instructions for code:

### Bad Instructions ❌
"Build a bookshelf"

### Good Instructions ✅
1. Find pieces A, B, C
2. Connect A to B using screw type 1
3. Attach C at 90-degree angle
4. Test stability
5. Add shelves

PRPs do the same for code - break down vague requests into specific, testable steps.

## Real Example: Adding User Authentication

### Without Context Engineering
```
You: Add login to my app
AI: *Adds random auth library, breaks existing code*
```

### With Context Engineering
```
You: /generate-prp "User authentication with Supabase"
AI: *Creates detailed plan using your existing patterns*

Plan includes:
- Use existing Supabase client (lib/supabase/client.ts)
- Follow auth pattern from examples/supabase-auth-flow.tsx
- Add to existing routes structure
- Use your ShadCN/UI components
- Include your standard error handling

You: /execute-prp PRPs/user-auth.md
AI: *Builds exactly what you need, tests pass*
```

## Common Patterns

### Pattern 1: The TODO List
Claude can track tasks:
```
Create a blog with:
1. Post creation
2. Comments
3. Categories
4. Search
```
Claude automatically creates a TODO list and works through it.

### Pattern 2: The Validator
Validation Gatekeeper never allows broken code:
```
🔄 Run tests → ❌ Fail → 🔧 Fix → 🔄 Run tests → ✅ Pass
```

### Pattern 3: The Document Keeper
Documentation Manager updates docs automatically:
```
Code changes → README updates → API docs sync → Examples refresh
```

## Troubleshooting

### "Claude doesn't understand my project"
**Solution:** Run `/primer` to analyze your codebase first

### "Tests keep failing"
**Solution:** The Validation Gatekeeper will keep trying until they pass

### "Code doesn't match my style"
**Solution:** Update CLAUDE.md with specific examples of your style

### "Takes too long"
**Solution:** Break big features into smaller PRPs

## Best Practices for Beginners

### 1. Start Small
First project: "Add a dark mode toggle"
Not: "Build a social media platform"

### 2. Provide Examples
Good: "Make it like the UserProfile component in components/UserProfile.tsx"
Bad: "Make it nice"

### 3. Use Existing Patterns
```
Look at how we handle forms in components/ContactForm.tsx
and do the same for the new subscription form
```

### 4. Let Validation Gates Work
Don't skip tests! The system is designed to iterate until everything passes.

### 5. Review Generated Code
AI is your assistant, not your replacement. Always review what it creates.

## The Mental Model

Think of it like this:

1. **You're the Architect** 🏛️
   - You decide what to build
   - You set the standards
   - You approve the final result

2. **Claude is the Construction Crew** 🔨
   - Follows your blueprints
   - Uses your approved materials (code patterns)
   - Checks work against your standards

3. **The System is the Inspector** ✅
   - Validates everything automatically
   - Won't let bad code through
   - Ensures consistency

## Next Steps

1. **Try the Tutorial**
   ```bash
   cd examples/tutorial
   ./run-tutorial.sh
   ```

2. **Read Your Stack Guide**
   - Next.js users: `stacks/nextjs-supabase/README.md`
   - Python users: `stacks/python/README.md`

3. **Join the Community**
   - Ask questions
   - Share your PRPs
   - Learn from others

## Remember

🎯 **Goal**: Write less boilerplate, focus on business logic
🚫 **Not the Goal**: Replace human thinking with AI
✅ **Success**: AI handles the tedious parts correctly
📚 **Foundation**: Good context = Good results

---

## Quick Win Exercise

Try this right now:

1. Open Claude Code in any project
2. Run: `/primer`
3. Ask: "Add a simple health check endpoint at /api/health that returns { status: 'ok', timestamp: current time }"
4. Watch Claude use your project's patterns

Congratulations! You've just done context engineering! 🎉

---

*Remember: Context Engineering isn't about making AI smarter - it's about giving smart AI the right context to help you effectively.*