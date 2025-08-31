# Adaptive Template Generation

## Dynamic CLAUDE.md Generation

### Template Engine
```typescript
interface ProjectContext {
  name: string
  type: 'saas' | 'ai-app' | 'api' | 'website' | 'mobile' | 'cli'
  stack: string
  features: string[]
  scale: 'mvp' | 'production' | 'enterprise'
  team_size: 'solo' | 'small' | 'large'
}

function generateClaudeMd(context: ProjectContext): string {
  const sections = []
  
  // Header
  sections.push(`# ${context.name} - Claude Code Context\n`)
  
  // Project Overview
  sections.push(generateOverview(context))
  
  // Stack-specific rules
  sections.push(generateStackRules(context.stack))
  
  // Feature-specific patterns
  sections.push(generateFeaturePatterns(context.features))
  
  // Scale-specific considerations
  sections.push(generateScaleGuidelines(context.scale))
  
  // Team collaboration rules
  if (context.team_size !== 'solo') {
    sections.push(generateTeamGuidelines(context.team_size))
  }
  
  return sections.join('\n\n')
}
```

### Stack-Specific Templates

#### Next.js + Supabase Template
```markdown
## Stack: Next.js 15 + Supabase

### IMPORTANT Rules
- **IMPORTANT:** Always use Server Components by default
- **IMPORTANT:** Never expose SUPABASE_SERVICE_ROLE_KEY on client
- **Proactively** implement error boundaries for all routes
- Use streaming for large data sets
- Implement proper loading states

### File Structure
\`\`\`
app/
├── (auth)/          # Auth group routes
├── (dashboard)/     # Protected routes  
├── api/            # API routes
components/
├── ui/             # ShadCN components only
├── features/       # Feature components
lib/
├── supabase/       # Supabase clients
└── utils/          # Utilities
\`\`\`

### Code Patterns
{{INCLUDE_EXAMPLES}}
```

#### Python FastAPI Template
```markdown
## Stack: Python + FastAPI

### IMPORTANT Rules
- **IMPORTANT:** Use type hints for all functions
- **IMPORTANT:** Validate all inputs with Pydantic
- **Proactively** handle async operations properly
- Follow REST conventions strictly
- Document all endpoints with OpenAPI

### File Structure
\`\`\`
app/
├── api/
│   └── endpoints/   # API endpoints
├── core/           # Core configuration
├── models/         # SQLAlchemy models
├── schemas/        # Pydantic schemas
└── services/       # Business logic
\`\`\`
```

### Feature-Specific Patterns

#### Authentication Pattern
```typescript
const authPattern = `
## Authentication Patterns

### Middleware Protection
\`\`\`typescript
// middleware.ts
import { createServerClient } from '@/lib/supabase/server'

export async function middleware(request: NextRequest) {
  const supabase = createServerClient()
  const { data: { user } } = await supabase.auth.getUser()
  
  if (!user && request.nextUrl.pathname.startsWith('/dashboard')) {
    return NextResponse.redirect(new URL('/login', request.url))
  }
}
\`\`\`

### Auth Context Pattern
\`\`\`typescript
// lib/auth/provider.tsx
'use client'
export function AuthProvider({ children }: { children: React.ReactNode }) {
  // Auth state management
}
\`\`\`
`
```

#### AI/RAG Pattern
```typescript
const ragPattern = `
## RAG Implementation Patterns

### Document Processing
\`\`\`typescript
// lib/ai/embeddings.ts
export async function processDocument(content: string) {
  const chunks = chunkText(content)
  const embeddings = await Promise.all(
    chunks.map(chunk => generateEmbedding(chunk))
  )
  return await storeEmbeddings(embeddings)
}
\`\`\`

### Search Pattern
\`\`\`typescript
// lib/ai/search.ts
export async function semanticSearch(query: string) {
  const embedding = await generateEmbedding(query)
  return await supabase.rpc('match_documents', {
    query_embedding: embedding,
    match_threshold: 0.7
  })
}
\`\`\`
`
```

## Dynamic PRP Generation

### PRP Template Factory
```typescript
class PRPTemplateFactory {
  static generate(feature: string, context: ProjectContext): string {
    const template = this.getBaseTemplate()
    
    // Customize based on feature
    template.goal = this.generateGoal(feature, context)
    template.tasks = this.generateTasks(feature, context)
    template.validation = this.generateValidation(feature, context)
    template.examples = this.selectExamples(feature, context)
    
    return this.renderTemplate(template)
  }
  
  private static generateTasks(feature: string, context: ProjectContext) {
    const taskMap = {
      'auth': [
        'Set up authentication provider',
        'Create login/signup pages',
        'Implement middleware protection',
        'Add session management',
        'Create user profile'
      ],
      'payments': [
        'Set up Stripe client',
        'Create pricing page',
        'Implement subscription flow',
        'Add webhook handlers',
        'Create billing dashboard'
      ],
      'ai-chat': [
        'Set up OpenAI client',
        'Create chat interface',
        'Implement streaming',
        'Add conversation history',
        'Create system prompts'
      ]
    }
    
    return taskMap[feature] || []
  }
}
```

## Example Selection Engine

### Smart Example Selector
```typescript
class ExampleSelector {
  private examples = {
    'auth': {
      'nextjs-supabase': [
        'supabase-auth-flow.tsx',
        'middleware.ts',
        'auth-provider.tsx'
      ],
      'python-fastapi': [
        'auth-endpoints.py',
        'jwt-handler.py',
        'user-crud.py'
      ]
    },
    'payments': {
      'nextjs-supabase': [
        'stripe-checkout.tsx',
        'webhook-handler.ts',
        'subscription-manager.ts'
      ]
    },
    'ai': {
      'nextjs-supabase': [
        'pgvector-rag-pattern.ts',
        'chat-interface.tsx',
        'embedding-service.ts'
      ]
    }
  }
  
  select(features: string[], stack: string): string[] {
    const selected = []
    
    for (const feature of features) {
      const examples = this.examples[feature]?.[stack] || []
      selected.push(...examples)
    }
    
    return selected
  }
}
```

## Conversation-Driven Customization

### Dynamic Prompting
```typescript
class ConversationCustomizer {
  async customizeBasedOnResponses(responses: UserResponses) {
    const customizations = {
      templates: [],
      examples: [],
      commands: []
    }
    
    // Analyze responses for specific needs
    if (responses.mentions('real-time')) {
      customizations.examples.push('realtime-subscriptions.ts')
      customizations.templates.push('realtime-pattern.md')
    }
    
    if (responses.mentions('team') || responses.mentions('multi-user')) {
      customizations.examples.push('rbac-pattern.ts')
      customizations.templates.push('team-features.md')
      customizations.commands.push('add-team-member')
    }
    
    if (responses.mentions('mobile')) {
      customizations.templates.push('mobile-api-pattern.md')
      customizations.examples.push('cors-config.ts')
    }
    
    return customizations
  }
}
```

## File Generation Templates

### Component Generator
```typescript
function generateComponent(name: string, type: string): string {
  const templates = {
    'page': `
export default async function ${name}Page() {
  return (
    <div className="container mx-auto py-10">
      <h1 className="text-3xl font-bold">${name}</h1>
    </div>
  )
}`,
    'form': `
'use client'

import { useForm } from 'react-hook-form'
import { zodResolver } from '@hookform/resolvers/zod'
import * as z from 'zod'
import { Button } from '@/components/ui/button'
import { Form } from '@/components/ui/form'

const formSchema = z.object({
  // Define schema
})

export function ${name}Form() {
  const form = useForm<z.infer<typeof formSchema>>({
    resolver: zodResolver(formSchema)
  })
  
  async function onSubmit(values: z.infer<typeof formSchema>) {
    // Handle submission
  }
  
  return (
    <Form {...form}>
      <form onSubmit={form.handleSubmit(onSubmit)}>
        {/* Form fields */}
        <Button type="submit">Submit</Button>
      </form>
    </Form>
  )
}`,
    'api': `
import { NextRequest, NextResponse } from 'next/server'
import { createServerClient } from '@/lib/supabase/server'

export async function GET(request: NextRequest) {
  const supabase = createServerClient()
  
  // Implementation
  
  return NextResponse.json({ success: true })
}

export async function POST(request: NextRequest) {
  const supabase = createServerClient()
  const body = await request.json()
  
  // Implementation
  
  return NextResponse.json({ success: true })
}`
  }
  
  return templates[type] || ''
}
```

## Adaptive Documentation

### README Generator
```typescript
function generateReadme(context: ProjectContext): string {
  return `
# ${context.name}

## Overview
${context.description || 'Built with context engineering principles'}

## Tech Stack
- **Framework:** ${context.stack}
- **Features:** ${context.features.join(', ')}
- **Scale:** ${context.scale}

## Getting Started

### Prerequisites
\`\`\`bash
node >= 18.0.0
npm >= 9.0.0
\`\`\`

### Installation
\`\`\`bash
npm install
\`\`\`

### Environment Setup
Copy \`.env.local.example\` to \`.env.local\` and fill in your values:
\`\`\`bash
cp .env.local.example .env.local
\`\`\`

### Development
\`\`\`bash
npm run dev
\`\`\`

## Project Structure
\`\`\`
${generateTreeStructure(context)}
\`\`\`

## Available Commands
- \`/primer\` - Analyze codebase
- \`/generate-prp\` - Create implementation plan
- \`/execute-prp\` - Execute implementation
- \`/quality-gate\` - Run validation

## Features
${context.features.map(f => `- ✅ ${f}`).join('\n')}

## Context Engineering
This project uses context engineering for AI-assisted development.
See \`CLAUDE.md\` for project context and rules.
`
}
```

## Success Validation

### Post-Setup Checks
```typescript
async function validateSetup(projectPath: string): Promise<ValidationResult> {
  const checks = [
    { name: 'Package.json exists', test: () => fileExists('package.json') },
    { name: 'Dependencies installed', test: () => dirExists('node_modules') },
    { name: 'CLAUDE.md created', test: () => fileExists('CLAUDE.md') },
    { name: 'Git initialized', test: () => dirExists('.git') },
    { name: 'Dev server runs', test: async () => await testDevServer() },
    { name: 'TypeScript compiles', test: async () => await runTypeCheck() }
  ]
  
  const results = await Promise.all(
    checks.map(async check => ({
      name: check.name,
      passed: await check.test()
    }))
  )
  
  return {
    success: results.every(r => r.passed),
    results
  }
}
```