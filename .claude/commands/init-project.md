# Command: init-project

Initialize a new project with context engineering from an empty directory through intelligent conversation.

## Usage
`/init-project` - Start interactive project setup

## Conversation Flow

### Phase 1: Project Discovery
1. **Project Vision**
   - What are you building today?
   - Who is your target user?
   - What problem does this solve?

2. **Technical Requirements**
   - Expected scale (MVP, Production, Enterprise)
   - Performance needs (realtime, batch, static)
   - Security requirements (public, authenticated, sensitive data)

### Phase 2: Stack Selection
Based on the project type, suggest appropriate stacks:

#### For Web Applications:
- **Full Stack**: Next.js + Supabase + ShadCN/UI
- **API First**: FastAPI + PostgreSQL
- **Static Site**: Next.js + Markdown + Tailwind

#### For AI Applications:
- **RAG System**: Next.js + Supabase + pgvector + OpenAI
- **Agent System**: Python + CrewAI + LangChain
- **Workflow Automation**: n8n + Supabase + webhooks

### Phase 3: Feature Discovery
Ask about specific features needed:
- Authentication (email, OAuth, magic links)
- Search (basic, full-text, semantic/RAG)
- AI features (chat, agents, embeddings)
- File handling (uploads, processing, storage)
- Payments (Stripe, subscriptions)
- Analytics (tracking, dashboards)
- Notifications (email, push, in-app)

### Phase 4: Development Preferences
- Testing framework preference
- Deployment target (Vercel, AWS, self-hosted)
- CI/CD preferences
- Team size and collaboration needs

## Implementation Steps

### Step 1: Create Base Project
Based on stack selection:

```bash
# For Next.js + Supabase
npx create-next-app@latest PROJECT_NAME -e with-supabase --typescript --tailwind --app --no-src-dir --import-alias "@/*"

# Install ShadCN/UI
npx shadcn-ui@latest init -y

# Add commonly needed components
npx shadcn-ui@latest add button card form input label alert dropdown-menu avatar dialog toast
```

### Step 2: Set Up Context Engineering Structure
```bash
# Create directory structure
mkdir -p .claude/commands .claude/agents .claude/hooks
mkdir -p PRPs examples docs lib/services lib/hooks components/features
```

### Step 3: Generate CLAUDE.md
Create a comprehensive CLAUDE.md with:
- Project overview from conversation
- Selected stack details
- Code patterns for chosen features
- Testing requirements
- Validation gates

### Step 4: Create Feature-Specific Examples
Based on selected features, copy relevant examples:
- If RAG: Include pgvector-rag-pattern.ts
- If Auth: Include supabase-auth-flow.tsx
- If AI Agents: Include crewai-integration.py
- If Workflows: Include n8n-workflow-integration.ts

### Step 5: Generate Initial PRPs
Create starter PRPs for requested features:
- Authentication setup
- Database schema
- Core features
- Deployment configuration

### Step 6: Set Up Development Environment
```bash
# Environment variables
cat > .env.local << EOF
# Generated from conversation
NEXT_PUBLIC_SUPABASE_URL=your-project-url
NEXT_PUBLIC_SUPABASE_ANON_KEY=your-anon-key
# Add other vars based on features
EOF

# Git initialization
git init
git add .
git commit -m "Initial project setup with context engineering"
```

### Step 7: Install Dependencies
Based on features selected:
```bash
# Core dependencies
npm install

# Feature-specific
npm install openai ai # for AI features
npm install @supabase/supabase-js # for Supabase
npm install zod react-hook-form # for forms
```

### Step 8: Create Custom Commands
Generate project-specific commands:
- /add-feature - Add new features with context
- /run-tests - Run validation gates
- /deploy - Deploy to selected platform

## Adaptive Templates

### For SaaS Applications
- Multi-tenant database schema
- Subscription management
- Admin dashboard
- API rate limiting

### For AI Applications
- Embedding pipeline
- Vector search
- Model management
- Prompt templates

### For Content Sites
- MDX setup
- SEO optimization
- Static generation
- Content management

## Conversation Example

```
Claude: Welcome! I'll help you set up a new project with context engineering best practices.

What are you building today? (Be as specific as you like)

User: A SaaS app for team productivity tracking with AI insights

Claude: Excellent! A productivity tracking SaaS with AI. Let me understand your needs better:

1. How will teams use this? (dashboards, API, both?)
User: Both - web dashboard and API for integrations

2. What kind of AI insights? 
   a) Automated summaries
   b) Predictive analytics  
   c) Anomaly detection
   d) Natural language queries
User: a, b, and d

3. Team size expectation?
   a) Small teams (< 10)
   b) Medium (10-100)
   c) Enterprise (100+)
User: b

Claude: Perfect! Based on your needs, I recommend:

**Stack:**
- Next.js 15 + Supabase (scalable, real-time features)
- ShadCN/UI (professional components)
- pgvector (for AI semantic search)
- OpenAI API (for insights and NLP)

**Key Features I'll Set Up:**
- Multi-tenant architecture
- Team management with roles
- RESTful API with rate limiting
- AI-powered dashboard
- Natural language query interface
- Predictive analytics pipeline

**Authentication:**
- Email/password
- Google OAuth
- Team invitations

Does this match your vision? Any adjustments needed?

User: Add Slack integration

Claude: Great! I'll include Slack integration for notifications and commands.

Let me set everything up for you...

[Creates project with all configurations]

Your project is ready! Here's what I've created:

📁 Structure:
- Full Next.js + Supabase setup
- Context engineering files (CLAUDE.md, examples)
- PRPs for each major feature
- Slack webhook integration templates

🚀 Next Steps:
1. Set up Supabase project: npx supabase init
2. Configure environment variables in .env.local
3. Run development server: npm run dev

Ready PRPs:
- /execute-prp PRPs/auth-system.md
- /execute-prp PRPs/team-management.md
- /execute-prp PRPs/ai-insights.md
- /execute-prp PRPs/slack-integration.md

Would you like to start with any specific feature?
```

## Success Criteria
- Project runs successfully after setup
- All context files are properly configured
- Examples match selected features
- PRPs are ready for execution
- Developer can immediately start building

## Important Notes
- **IMPORTANT**: Always create .env.local with placeholders
- **Proactively** suggest features based on project type
- Create comprehensive examples for selected stack
- Ensure all generated code follows best practices
- Set up git with proper .gitignore