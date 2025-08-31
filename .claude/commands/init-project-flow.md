# Project Initialization Decision Tree

## Interview Flow Logic

### Start: Project Type Detection
```mermaid
graph TD
    Start[What are you building?] --> Parse{Parse Response}
    Parse --> SaaS[SaaS Application]
    Parse --> AI[AI Application]
    Parse --> API[API Service]
    Parse --> Web[Website]
    Parse --> Mobile[Mobile App]
    Parse --> CLI[CLI Tool]
    Parse --> Other[Other/Custom]
```

### SaaS Application Flow
```mermaid
graph TD
    SaaS[SaaS Detected] --> Auth{Auth Needs?}
    Auth --> MultiTenant{Multi-tenant?}
    MultiTenant --> Payments{Payments?}
    Payments --> AI_Features{AI Features?}
    AI_Features --> Stack[Recommend: NextJS + Supabase]
```

### Feature Detection Keywords
```javascript
const featureKeywords = {
  auth: ['login', 'users', 'authentication', 'signup', 'oauth'],
  payments: ['subscription', 'billing', 'stripe', 'payments', 'pricing'],
  ai: ['AI', 'GPT', 'chat', 'intelligent', 'smart', 'ML', 'agents'],
  search: ['search', 'find', 'query', 'filter', 'RAG'],
  realtime: ['realtime', 'live', 'instant', 'collaborative', 'sync'],
  files: ['upload', 'files', 'documents', 'images', 'storage'],
  analytics: ['analytics', 'metrics', 'dashboard', 'tracking', 'insights'],
  workflow: ['automation', 'workflow', 'pipeline', 'integration', 'webhook'],
  mobile: ['iOS', 'Android', 'React Native', 'Flutter', 'mobile'],
  team: ['team', 'collaboration', 'multi-user', 'organization', 'workspace']
}
```

## Intelligent Stack Matching

### Decision Matrix
| Project Type | Features | Recommended Stack |
|-------------|----------|-------------------|
| SaaS + AI + Realtime | Auth, Payments, Search | Next.js + Supabase + pgvector |
| API + High Performance | Rate limiting, Caching | FastAPI + Redis + PostgreSQL |
| Content + SEO | Markdown, Static | Next.js + MDX + Tailwind |
| AI Agents + Workflows | Automation, Integration | Python + CrewAI + n8n |
| Mobile + Backend | Push, Sync | React Native + Supabase |

## Conversation Templates

### Opening Questions
```typescript
const openingQuestions = {
  vision: "What are you building today? (Describe your project idea)",
  
  // Analyze response for keywords
  analyzeVision: (response: string) => {
    const detected = {
      type: detectProjectType(response),
      features: detectFeatures(response),
      scale: detectScale(response)
    }
    return detected
  },
  
  // Follow-up based on detection
  clarifyFeatures: (detected: any) => {
    const questions = []
    
    if (!detected.features.auth) {
      questions.push("Will users need to log in?")
    }
    
    if (detected.type === 'saas' && !detected.features.payments) {
      questions.push("Will this have paid plans?")
    }
    
    if (mentionsData(detected)) {
      questions.push("What kind of data will you store?")
    }
    
    return questions
  }
}
```

### Smart Defaults
```typescript
const smartDefaults = {
  'saas': {
    stack: 'nextjs-supabase',
    auth: true,
    database: true,
    features: ['auth', 'dashboard', 'api', 'billing'],
    components: ['forms', 'tables', 'charts', 'modals']
  },
  
  'ai-app': {
    stack: 'nextjs-supabase',
    features: ['rag', 'chat', 'embeddings', 'agents'],
    database: true,
    vectorDB: true
  },
  
  'api': {
    stack: 'fastapi',
    features: ['rest', 'auth', 'rate-limiting', 'docs'],
    database: true
  },
  
  'website': {
    stack: 'nextjs-static',
    features: ['seo', 'blog', 'contact'],
    database: false
  }
}
```

## Adaptive Feature Selection

### Feature Dependency Graph
```javascript
const featureDependencies = {
  'rag-search': ['database', 'embeddings', 'vector-store'],
  'payments': ['auth', 'database', 'webhooks'],
  'team-features': ['auth', 'database', 'permissions'],
  'ai-agents': ['llm-integration', 'prompt-management'],
  'notifications': ['auth', 'queue-system'],
  'file-uploads': ['storage', 'database'],
  'analytics': ['database', 'tracking', 'dashboard']
}

// Auto-include dependencies
function resolveFeatures(selected: string[]): string[] {
  const resolved = new Set(selected)
  
  for (const feature of selected) {
    const deps = featureDependencies[feature] || []
    deps.forEach(dep => resolved.add(dep))
  }
  
  return Array.from(resolved)
}
```

## Response Patterns

### Pattern 1: Clear Technical User
```
User: "I need a Next.js app with Supabase auth and Stripe subscriptions"
Claude: Great! I see you know exactly what you want. Let me set up:
- Next.js 15 with App Router
- Supabase authentication
- Stripe subscription integration
Any specific features beyond the basics?
```

### Pattern 2: Non-Technical Vision
```
User: "I want to build something like Notion but for recipes"
Claude: Interesting! A collaborative recipe management platform. This suggests:
- Rich text editing for recipes
- Organization/categorization
- Sharing capabilities
- Possibly collaborative editing

Would you like:
1. Public recipe sharing?
2. Team workspaces?
3. AI-powered recipe suggestions?
```

### Pattern 3: Vague Request
```
User: "I need a web app"
Claude: I'd love to help! To recommend the best setup, could you tell me:
1. What problem does your app solve?
2. Who will use it?
3. Do you have any similar apps in mind?
```

## File Generation Logic

### Core Files Always Created
```typescript
const coreFiles = [
  'CLAUDE.md',
  'README.md',
  '.gitignore',
  '.env.local.example',
  'package.json'
]
```

### Conditional File Generation
```typescript
const conditionalFiles = {
  'auth': [
    'lib/auth/provider.tsx',
    'app/(auth)/login/page.tsx',
    'app/(auth)/signup/page.tsx',
    'middleware.ts'
  ],
  
  'database': [
    'lib/database/client.ts',
    'prisma/schema.prisma',
    'supabase/migrations/init.sql'
  ],
  
  'ai': [
    'lib/ai/embeddings.ts',
    'lib/ai/chat.ts',
    'app/api/chat/route.ts'
  ],
  
  'payments': [
    'lib/stripe/client.ts',
    'app/api/webhooks/stripe/route.ts',
    'app/(dashboard)/billing/page.tsx'
  ]
}
```

## Example Conversations

### Example 1: E-commerce Platform
```
Claude: What are you building today?
User: An online marketplace for handmade goods

Claude: Nice! A marketplace platform. Let me understand the key features:

Will you need:
✓ Seller accounts and buyer accounts?
✓ Product listings with images?
✓ Payment processing?
✓ Search and filtering?

User: Yes to all, plus reviews and ratings

Claude: Perfect! I'll set up:
- Multi-role authentication (buyers/sellers)
- Product catalog with Supabase
- Stripe Connect for marketplace payments
- Full-text search with filters
- Review system with ratings

Any additional features like:
- Messaging between buyers/sellers?
- Inventory management?
- Analytics dashboard for sellers?
```

### Example 2: Internal Tool
```
Claude: What are you building today?
User: Internal tool for our HR team to track employee onboarding

Claude: An HR onboarding tracker - great! For internal tools, I'll focus on:

Core features:
- Authentication (SSO or email?)
- Employee onboarding workflows
- Task tracking and assignments
- Progress dashboards

Your team size and needs:
1. How many HR team members?
2. Integration with existing systems (Slack, Google Workspace)?
3. Need for automated reminders?

User: 5 HR members, yes Slack, yes reminders

Claude: Setting up:
- Next.js + Supabase (great for small teams)
- Slack webhooks for notifications
- Automated reminder system with n8n
- Role-based access (HR, Managers, New Employees)
- Onboarding checklist templates
```

## Validation Questions

Before generating files, confirm:

1. **Stack Confirmation**
   "Based on our discussion, I'm setting up [STACK]. Sound good?"

2. **Feature Confirmation**
   "I'll include: [FEATURES]. Anything missing?"

3. **Scale Confirmation**
   "Optimizing for [SCALE]. Will this grow beyond that?"

4. **Integration Confirmation**
   "Any existing systems to integrate with?"

## Post-Setup Guidance

After setup completes:

```
✅ Project initialized successfully!

📁 What I've created:
- Complete Next.js + Supabase project
- Context engineering setup (CLAUDE.md, PRPs)
- Example implementations for your features
- Custom commands for your workflow

🚀 Immediate next steps:
1. npm run dev - Start development server
2. Set up Supabase project at supabase.com
3. Copy environment variables to .env.local

📝 Ready-to-execute PRPs:
- /execute-prp PRPs/[first-feature].md
- /execute-prp PRPs/[second-feature].md

💡 Try this first:
"Show me the example auth flow" - See how authentication works
"Run /primer" - Let me analyze your new project structure

Need help with any specific feature?
```