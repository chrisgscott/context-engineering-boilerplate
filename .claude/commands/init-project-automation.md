# Stack-Specific Setup Automation

## Automated Setup Scripts

### Next.js + Supabase + ShadCN Stack
```bash
# Function: setup_nextjs_supabase
setup_nextjs_supabase() {
  local PROJECT_NAME=$1
  local FEATURES=$2
  
  echo "🚀 Creating Next.js + Supabase project..."
  
  # Create Next.js with Supabase template
  npx create-next-app@latest "$PROJECT_NAME" \
    -e with-supabase \
    --typescript \
    --tailwind \
    --app \
    --no-src-dir \
    --import-alias "@/*" \
    --no-interactive
  
  cd "$PROJECT_NAME"
  
  # Initialize ShadCN/UI
  npx shadcn-ui@latest init -y \
    --style=default \
    --tailwind-config=tailwind.config.ts \
    --components-dir=components \
    --utils-dir=lib/utils \
    --no-css-variables
  
  # Add essential components
  npx shadcn-ui@latest add \
    button card dialog form input label \
    select tabs toast alert badge \
    dropdown-menu avatar sheet \
    --no-interactive
  
  # Feature-specific components
  if [[ $FEATURES == *"dashboard"* ]]; then
    npx shadcn-ui@latest add \
      table chart skeleton \
      --no-interactive
  fi
  
  if [[ $FEATURES == *"auth"* ]]; then
    npx shadcn-ui@latest add \
      separator checkbox \
      --no-interactive
  fi
}
```

### Python + FastAPI Stack
```bash
# Function: setup_python_fastapi
setup_python_fastapi() {
  local PROJECT_NAME=$1
  
  echo "🐍 Creating Python + FastAPI project..."
  
  mkdir "$PROJECT_NAME"
  cd "$PROJECT_NAME"
  
  # Create virtual environment
  python -m venv venv
  source venv/bin/activate
  
  # Install dependencies
  cat > requirements.txt << EOF
fastapi==0.104.1
uvicorn[standard]==0.24.0
python-dotenv==1.0.0
sqlalchemy==2.0.23
alembic==1.12.1
pydantic==2.5.0
python-jose[cryptography]==3.3.0
passlib[bcrypt]==1.7.4
python-multipart==0.0.6
httpx==0.25.1
pytest==7.4.3
pytest-asyncio==0.21.1
EOF
  
  pip install -r requirements.txt
  
  # Create project structure
  mkdir -p app/api/endpoints app/core app/models app/schemas tests
  
  # Create main.py
  cat > app/main.py << 'EOF'
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.core.config import settings

app = FastAPI(title=settings.PROJECT_NAME)

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.ALLOWED_ORIGINS,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.get("/")
async def root():
    return {"message": "API is running"}
EOF
}
```

### AI Application Stack
```bash
# Function: setup_ai_application
setup_ai_application() {
  local PROJECT_NAME=$1
  local AI_FEATURES=$2
  
  echo "🤖 Setting up AI application..."
  
  # Start with Next.js base
  setup_nextjs_supabase "$PROJECT_NAME" "ai"
  
  # Add AI-specific dependencies
  npm install \
    openai \
    ai \
    langchain \
    @langchain/openai \
    @pinecone-database/pinecone \
    uuid \
    zod
  
  # Create AI service structure
  mkdir -p lib/ai lib/agents lib/embeddings
  
  # Add pgvector setup for Supabase
  cat > supabase/migrations/01_enable_pgvector.sql << 'EOF'
-- Enable pgvector extension
CREATE EXTENSION IF NOT EXISTS vector;

-- Create embeddings table
CREATE TABLE documents (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  content TEXT NOT NULL,
  embedding vector(1536),
  metadata JSONB DEFAULT '{}',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Create similarity search function
CREATE OR REPLACE FUNCTION match_documents(
  query_embedding vector(1536),
  match_threshold float DEFAULT 0.7,
  match_count int DEFAULT 10
)
RETURNS TABLE (
  id uuid,
  content text,
  metadata jsonb,
  similarity float
)
LANGUAGE plpgsql
AS $$
BEGIN
  RETURN QUERY
  SELECT
    documents.id,
    documents.content,
    documents.metadata,
    1 - (documents.embedding <=> query_embedding) as similarity
  FROM documents
  WHERE 1 - (documents.embedding <=> query_embedding) > match_threshold
  ORDER BY documents.embedding <=> query_embedding
  LIMIT match_count;
END;
$$;
EOF
  
  # Set up CrewAI if needed
  if [[ $AI_FEATURES == *"agents"* ]]; then
    setup_crewai_integration
  fi
}
```

## Feature-Specific Installations

### Authentication Setup
```bash
setup_auth_feature() {
  echo "🔐 Setting up authentication..."
  
  # Create auth structure
  mkdir -p app/\(auth\) lib/auth middleware
  
  # Copy auth templates
  cp ${TEMPLATE_DIR}/auth/provider.tsx lib/auth/
  cp ${TEMPLATE_DIR}/auth/middleware.ts middleware.ts
  
  # Create auth pages
  create_auth_pages
}
```

### Database Setup
```bash
setup_database_feature() {
  local DB_TYPE=$1  # supabase, prisma, drizzle
  
  echo "🗄️ Setting up database..."
  
  case $DB_TYPE in
    "supabase")
      npx supabase init
      create_supabase_schemas
      ;;
    "prisma")
      npm install prisma @prisma/client
      npx prisma init
      ;;
    "drizzle")
      npm install drizzle-orm drizzle-kit
      create_drizzle_config
      ;;
  esac
}
```

### Payment Integration
```bash
setup_payments_feature() {
  echo "💳 Setting up payments..."
  
  npm install stripe @stripe/stripe-js
  
  mkdir -p app/api/webhooks/stripe lib/stripe
  
  # Create Stripe webhook handler
  cat > app/api/webhooks/stripe/route.ts << 'EOF'
import { headers } from 'next/headers'
import Stripe from 'stripe'

const stripe = new Stripe(process.env.STRIPE_SECRET_KEY!)

export async function POST(req: Request) {
  const body = await req.text()
  const signature = headers().get('stripe-signature')!
  
  let event: Stripe.Event
  
  try {
    event = stripe.webhooks.constructEvent(
      body,
      signature,
      process.env.STRIPE_WEBHOOK_SECRET!
    )
  } catch (err) {
    return new Response('Webhook Error', { status: 400 })
  }
  
  // Handle events
  switch (event.type) {
    case 'payment_intent.succeeded':
      // Handle successful payment
      break
    case 'customer.subscription.created':
      // Handle new subscription
      break
  }
  
  return new Response(null, { status: 200 })
}
EOF
}
```

## Environment Configuration

### Generate .env.local
```bash
generate_env_file() {
  local FEATURES=$1
  
  cat > .env.local << EOF
# Supabase
NEXT_PUBLIC_SUPABASE_URL=your-project-url
NEXT_PUBLIC_SUPABASE_ANON_KEY=your-anon-key
SUPABASE_SERVICE_ROLE_KEY=your-service-key
EOF
  
  if [[ $FEATURES == *"ai"* ]]; then
    cat >> .env.local << EOF

# AI Services
OPENAI_API_KEY=sk-...
EOF
  fi
  
  if [[ $FEATURES == *"payments"* ]]; then
    cat >> .env.local << EOF

# Stripe
STRIPE_SECRET_KEY=sk_...
STRIPE_WEBHOOK_SECRET=whsec_...
NEXT_PUBLIC_STRIPE_PUBLISHABLE_KEY=pk_...
EOF
  fi
  
  if [[ $FEATURES == *"email"* ]]; then
    cat >> .env.local << EOF

# Email
RESEND_API_KEY=re_...
EMAIL_FROM=noreply@example.com
EOF
  fi
}
```

## Git Setup
```bash
setup_git_repository() {
  echo "📝 Initializing git repository..."
  
  git init
  
  # Create comprehensive .gitignore
  cat > .gitignore << 'EOF'
# Dependencies
node_modules/
.pnp
.pnp.js

# Testing
coverage/
.nyc_output

# Next.js
.next/
out/
build/
dist/

# Production
*.local
.env*.local

# Debug
npm-debug.log*
yarn-debug.log*
yarn-error.log*

# IDE
.vscode/
.idea/
*.swp
*.swo
.DS_Store

# Supabase
supabase/.branches
supabase/.temp

# Python
__pycache__/
*.py[cod]
venv/
.pytest_cache/

# Claude
.claude/settings.local.json
.claude/logs/
EOF
  
  git add .
  git commit -m "Initial project setup with context engineering"
}
```

## Package.json Scripts
```bash
add_npm_scripts() {
  local FEATURES=$1
  
  # Add useful scripts
  npx json -I -f package.json \
    -e 'this.scripts["dev"] = "next dev"' \
    -e 'this.scripts["build"] = "next build"' \
    -e 'this.scripts["start"] = "next start"' \
    -e 'this.scripts["lint"] = "next lint"' \
    -e 'this.scripts["type-check"] = "tsc --noEmit"'
  
  if [[ $FEATURES == *"test"* ]]; then
    npx json -I -f package.json \
      -e 'this.scripts["test"] = "jest"' \
      -e 'this.scripts["test:watch"] = "jest --watch"' \
      -e 'this.scripts["test:coverage"] = "jest --coverage"'
  fi
  
  if [[ $FEATURES == *"database"* ]]; then
    npx json -I -f package.json \
      -e 'this.scripts["db:migrate"] = "supabase db push"' \
      -e 'this.scripts["db:generate"] = "supabase gen types typescript --local > lib/database.types.ts"'
  fi
}
```

## Context Engineering Files Generation

### Generate CLAUDE.md
```bash
generate_claude_md() {
  local PROJECT_NAME=$1
  local STACK=$2
  local FEATURES=$3
  
  cat > CLAUDE.md << EOF
# $PROJECT_NAME - Claude Code Context

## Project Overview
Project initialized with context engineering boilerplate.
Stack: $STACK
Features: $FEATURES

## Project Rules
- Always use Server Components by default
- Add 'use client' only when necessary
- Follow existing patterns in examples/
- Run tests before marking tasks complete

## Code Patterns
See examples/ directory for:
$(ls examples/ 2>/dev/null | sed 's/^/- /')

## Testing Requirements
- All new features must have tests
- Run validation gates before completion
- Use /quality-gate command

## Task Workflow
1. Understand requirement
2. Check examples
3. Implement feature
4. Run tests
5. Update documentation
EOF
}
```

### Generate Initial PRPs
```bash
generate_initial_prps() {
  local FEATURES=$1
  
  mkdir -p PRPs
  
  # Generate PRP for each major feature
  for feature in $(echo $FEATURES | tr ',' ' '); do
    cat > PRPs/${feature}.md << EOF
# Product Requirements Prompt - ${feature^}

## Goal
Implement ${feature} functionality

## Implementation Plan
1. Set up ${feature} structure
2. Create core components
3. Add API routes
4. Implement UI
5. Add tests

## Validation
- Tests must pass
- Documentation updated
- Code follows patterns in examples/

## References
- See examples/${feature}-example.*
- Follow patterns in CLAUDE.md
EOF
  done
}
```

## Master Setup Function
```bash
# Main function called by /init-project
init_project_setup() {
  local PROJECT_NAME=$1
  local PROJECT_TYPE=$2
  local STACK=$3
  local FEATURES=$4
  
  echo "🎯 Initializing $PROJECT_NAME..."
  
  # Stack-specific setup
  case $STACK in
    "nextjs-supabase")
      setup_nextjs_supabase "$PROJECT_NAME" "$FEATURES"
      ;;
    "python-fastapi")
      setup_python_fastapi "$PROJECT_NAME"
      ;;
    "ai-application")
      setup_ai_application "$PROJECT_NAME" "$FEATURES"
      ;;
  esac
  
  # Feature installations
  for feature in $(echo $FEATURES | tr ',' ' '); do
    case $feature in
      "auth") setup_auth_feature ;;
      "database") setup_database_feature "supabase" ;;
      "payments") setup_payments_feature ;;
      "ai") setup_ai_feature ;;
    esac
  done
  
  # Context engineering setup
  generate_claude_md "$PROJECT_NAME" "$STACK" "$FEATURES"
  generate_initial_prps "$FEATURES"
  generate_env_file "$FEATURES"
  
  # Final setup
  add_npm_scripts "$FEATURES"
  setup_git_repository
  
  echo "✅ Project initialized successfully!"
}
```