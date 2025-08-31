# NextJS 15 + Supabase + ShadCN/UI - Claude Code Context

## Project Stack
- **Framework:** Next.js 15 (App Router)
- **UI:** ShadCN/UI + Tailwind CSS
- **Database:** Supabase (PostgreSQL + pgvector)
- **Auth:** Supabase Auth
- **AI Orchestration:** CrewAI
- **Automation:** n8n (self-hosted)
- **Language:** TypeScript (strict mode)

## Project Structure
```
src/
├── app/                    # Next.js 15 app directory
│   ├── (auth)/            # Auth group routes
│   ├── (dashboard)/       # Protected routes
│   ├── api/               # API routes
│   └── layout.tsx         # Root layout
├── components/
│   ├── ui/                # ShadCN/UI components
│   └── features/          # Feature-specific components
├── lib/
│   ├── supabase/          # Supabase clients and utilities
│   ├── crew/              # CrewAI agents and tasks
│   ├── n8n/               # n8n webhook integrations
│   └── utils/             # Utility functions
├── hooks/                 # Custom React hooks
└── types/                 # TypeScript types
```

## IMPORTANT Guidelines

### Next.js 15 Specific
- **IMPORTANT:** Always use Server Components by default, only add 'use client' when necessary
- **IMPORTANT:** Use the new `async` components for data fetching
- **Proactively** implement proper error boundaries and loading states
- Always use `next/dynamic` for heavy client components
- Implement proper metadata for SEO

### Supabase Integration
- **IMPORTANT:** Never expose service role key on client side
- Always use Row Level Security (RLS) policies
- **Proactively** handle auth state changes
- Use Supabase client utilities from `lib/supabase/`
- Implement proper error handling for database operations

### ShadCN/UI Patterns
- **IMPORTANT:** Always use ShadCN/UI components from `components/ui/`
- Never install UI libraries directly - use `npx shadcn-ui@latest add [component]`
- Follow the existing theming patterns with CSS variables
- Use `cn()` utility for className composition

## Code Patterns

### Server Component Data Fetching
```typescript
// app/posts/page.tsx
import { createServerClient } from '@/lib/supabase/server'

export default async function PostsPage() {
  const supabase = createServerClient()
  const { data: posts, error } = await supabase
    .from('posts')
    .select('*')
    .order('created_at', { ascending: false })
  
  if (error) throw error
  
  return <PostsList posts={posts} />
}
```

### Client Component with Supabase
```typescript
'use client'
import { createBrowserClient } from '@/lib/supabase/client'
import { useEffect, useState } from 'react'

export function RealtimeComponent() {
  const supabase = createBrowserClient()
  const [data, setData] = useState([])
  
  useEffect(() => {
    const channel = supabase
      .channel('realtime-updates')
      .on('postgres_changes', {
        event: '*',
        schema: 'public',
        table: 'items'
      }, (payload) => {
        // Handle realtime updates
      })
      .subscribe()
    
    return () => { supabase.removeChannel(channel) }
  }, [])
  
  return <div>{/* Component JSX */}</div>
}
```

### ShadCN/UI Form Pattern
```typescript
'use client'
import { zodResolver } from '@hookform/resolvers/zod'
import { useForm } from 'react-hook-form'
import * as z from 'zod'
import { Button } from '@/components/ui/button'
import { Form, FormControl, FormField, FormItem, FormLabel, FormMessage } from '@/components/ui/form'
import { Input } from '@/components/ui/input'

const formSchema = z.object({
  email: z.string().email(),
  name: z.string().min(2)
})

export function MyForm() {
  const form = useForm<z.infer<typeof formSchema>>({
    resolver: zodResolver(formSchema),
    defaultValues: { email: '', name: '' }
  })
  
  async function onSubmit(values: z.infer<typeof formSchema>) {
    // Handle submission
  }
  
  return (
    <Form {...form}>
      <form onSubmit={form.handleSubmit(onSubmit)}>
        {/* Form fields */}
      </form>
    </Form>
  )
}
```

### Supabase Auth Pattern
```typescript
// lib/supabase/middleware.ts
import { createServerClient } from '@supabase/ssr'
import { NextResponse, type NextRequest } from 'next/server'

export async function updateSession(request: NextRequest) {
  let response = NextResponse.next({ request })
  
  const supabase = createServerClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!,
    {
      cookies: {
        get(name: string) {
          return request.cookies.get(name)?.value
        },
        set(name: string, value: string, options: CookieOptions) {
          response.cookies.set({ name, value, ...options })
        },
        remove(name: string, options: CookieOptions) {
          response.cookies.set({ name, value: '', ...options })
        }
      }
    }
  )
  
  await supabase.auth.getUser()
  return response
}
```

### pgvector Similarity Search
```typescript
// API route for vector search
export async function POST(req: Request) {
  const { query, threshold = 0.7 } = await req.json()
  const supabase = createServerClient()
  
  // Generate embedding (example with OpenAI)
  const embedding = await generateEmbedding(query)
  
  const { data, error } = await supabase.rpc('match_documents', {
    query_embedding: embedding,
    match_threshold: threshold,
    match_count: 10
  })
  
  if (error) throw error
  return Response.json(data)
}
```

### CrewAI Integration Pattern
```python
# lib/crew/agents/research_agent.py
from crewai import Agent, Task, Crew
from langchain.tools import DuckDuckGoSearchRun

class ResearchAgent:
    def __init__(self):
        self.search_tool = DuckDuckGoSearchRun()
        
        self.agent = Agent(
            role='Research Analyst',
            goal='Find and analyze relevant information',
            backstory='Expert researcher with deep analytical skills',
            tools=[self.search_tool],
            verbose=True
        )
    
    def create_task(self, topic: str) -> Task:
        return Task(
            description=f"Research {topic} and provide comprehensive analysis",
            agent=self.agent,
            expected_output="Detailed research report with citations"
        )
```

### n8n Webhook Integration
```typescript
// app/api/n8n/webhook/route.ts
import { headers } from 'next/headers'
import { createServerClient } from '@/lib/supabase/server'

export async function POST(req: Request) {
  const headersList = headers()
  const webhookKey = headersList.get('x-n8n-webhook-key')
  
  // Verify webhook authenticity
  if (webhookKey !== process.env.N8N_WEBHOOK_KEY) {
    return Response.json({ error: 'Unauthorized' }, { status: 401 })
  }
  
  const data = await req.json()
  const supabase = createServerClient()
  
  // Process webhook data
  const { error } = await supabase
    .from('workflow_events')
    .insert({ ...data, processed_at: new Date() })
  
  if (error) throw error
  return Response.json({ success: true })
}
```

## Testing Requirements

### Test Structure
```
__tests__/
├── unit/              # Unit tests
├── integration/       # Integration tests
├── e2e/              # End-to-end tests with Playwright
└── fixtures/         # Test data and mocks
```

### Test Commands
```bash
npm run test          # Run all tests
npm run test:unit     # Unit tests only
npm run test:e2e      # E2E tests
npm run test:watch    # Watch mode
```

### Testing Patterns
- Test Server Components with React Testing Library
- Mock Supabase client for unit tests
- Use Playwright for E2E tests
- Test API routes with supertest
- Mock n8n webhooks in tests

## Database Migrations

### Migration Pattern
```sql
-- supabase/migrations/[timestamp]_create_posts.sql
CREATE TABLE posts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title TEXT NOT NULL,
  content TEXT,
  embedding vector(1536),  -- For pgvector
  author_id UUID REFERENCES auth.users(id),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Enable RLS
ALTER TABLE posts ENABLE ROW LEVEL SECURITY;

-- Create policies
CREATE POLICY "Public read access" ON posts
  FOR SELECT USING (true);

CREATE POLICY "Users can insert own posts" ON posts
  FOR INSERT WITH CHECK (auth.uid() = author_id);

-- Create vector similarity search function
CREATE OR REPLACE FUNCTION match_documents(
  query_embedding vector(1536),
  match_threshold float,
  match_count int
)
RETURNS TABLE (
  id uuid,
  content text,
  similarity float
)
LANGUAGE plpgsql
AS $$
BEGIN
  RETURN QUERY
  SELECT
    posts.id,
    posts.content,
    1 - (posts.embedding <=> query_embedding) as similarity
  FROM posts
  WHERE 1 - (posts.embedding <=> query_embedding) > match_threshold
  ORDER BY posts.embedding <=> query_embedding
  LIMIT match_count;
END;
$$;
```

## Environment Variables
```env
# .env.local
NEXT_PUBLIC_SUPABASE_URL=your-project-url
NEXT_PUBLIC_SUPABASE_ANON_KEY=your-anon-key
SUPABASE_SERVICE_ROLE_KEY=your-service-key  # Server only!

# CrewAI
OPENAI_API_KEY=your-openai-key
CREW_AI_MODEL=gpt-4-turbo-preview

# n8n
N8N_WEBHOOK_URL=https://your-n8n-instance.com
N8N_WEBHOOK_KEY=your-webhook-secret
```

## Security Best Practices
- **IMPORTANT:** Never commit `.env.local` or any secrets
- Always use environment variables for sensitive data
- Implement RLS policies for all Supabase tables
- Validate all user inputs with Zod schemas
- Use CSRF protection for forms
- Implement rate limiting on API routes

## Performance Optimization
- Use `next/dynamic` for code splitting
- Implement React.Suspense boundaries
- Use Supabase connection pooling
- Cache expensive queries with React Cache
- Optimize images with next/image
- Use edge functions where appropriate

## Deployment Checklist
- [ ] Environment variables configured
- [ ] Supabase migrations applied
- [ ] RLS policies enabled
- [ ] Edge functions deployed
- [ ] n8n webhooks configured
- [ ] CrewAI agents tested
- [ ] Performance benchmarks met
- [ ] Security scan passed

---

Remember: This stack prioritizes type safety, real-time features, and AI integration. Always follow Next.js 15 best practices and Supabase security guidelines.