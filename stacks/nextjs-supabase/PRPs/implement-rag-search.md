# Product Requirements Prompt - Implement RAG-Powered Search

## Executive Summary
Implement a complete RAG (Retrieval Augmented Generation) search system using Supabase pgvector for embeddings, OpenAI for generation, and Next.js 15 for the UI.

## Detailed Requirements

### Functional Requirements
1. Document ingestion with automatic chunking
2. Vector similarity search with pgvector
3. Hybrid search (vector + keyword)
4. Streaming chat interface
5. Search result highlighting
6. Document management UI

### Non-Functional Requirements
- Sub-200ms search response time
- Support 10,000+ documents
- Handle concurrent searches
- Maintain search history
- Track usage analytics

## Implementation Plan

### Phase 1: Database Setup
1. Enable pgvector extension in Supabase
2. Create documents table with embedding column
3. Implement similarity search functions
4. Set up RLS policies

### Phase 2: Document Processing
1. Implement text chunking service
2. Create embedding generation with OpenAI
3. Build document ingestion API
4. Add batch processing support

### Phase 3: Search Implementation
1. Create vector search endpoint
2. Implement hybrid search
3. Add result ranking algorithm
4. Build search caching layer

### Phase 4: UI Components
1. Create search interface with ShadCN/UI
2. Implement streaming chat UI
3. Add document upload component
4. Build search history view

### Phase 5: Testing & Optimization
1. Write integration tests
2. Implement performance monitoring
3. Add error handling
4. Optimize embedding generation

## Code Examples

### Database Schema
```sql
-- From stacks/nextjs-supabase/examples/pgvector-rag-pattern.ts
CREATE TABLE documents (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title TEXT NOT NULL,
  content TEXT NOT NULL,
  metadata JSONB DEFAULT '{}',
  embedding vector(1536),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX documents_embedding_idx ON documents 
USING ivfflat (embedding vector_cosine_ops);
```

### Document Service Pattern
```typescript
// From stacks/nextjs-supabase/examples/pgvector-rag-pattern.ts
export class DocumentService {
  async ingestDocument(title: string, content: string) {
    const chunks = this.chunkText(content, 1000, 200)
    const documents = await Promise.all(
      chunks.map(async (chunk) => {
        const embedding = await this.generateEmbedding(chunk.text)
        return { title, content: chunk.text, embedding }
      })
    )
    return await this.supabase.from('documents').insert(documents)
  }
}
```

### Search Hook Pattern
```typescript
// From stacks/nextjs-supabase/examples/pgvector-rag-pattern.ts
export function useRAGChat() {
  const [useRAG, setUseRAG] = useState(true)
  const chat = useChat({
    api: '/api/chat',
    body: { useRAG }
  })
  return { ...chat, useRAG, setUseRAG }
}
```

## API Endpoints

### POST /api/documents/ingest
- Accepts document text or file upload
- Chunks and generates embeddings
- Stores in Supabase

### POST /api/search
- Accepts query string
- Returns similar documents
- Includes relevance scores

### POST /api/chat
- Streaming chat with RAG context
- OpenAI integration
- Session management

## Testing Strategy

### Unit Tests
- Text chunking algorithm
- Embedding generation
- Search ranking logic

### Integration Tests
- Document ingestion flow
- Search accuracy
- Chat response quality

### Performance Tests
- Search latency under load
- Embedding generation speed
- Concurrent user handling

## Validation Gates

**IMPORTANT:** Do not mark complete until:
1. All search queries return in < 200ms
2. Relevance scores > 0.8 for test queries
3. UI components fully responsive
4. Error handling for all edge cases
5. Documentation complete

## Dependencies
- @supabase/supabase-js
- openai
- ai (Vercel AI SDK)
- pgvector extension

## Success Metrics
- Search response time < 200ms
- Relevance score > 0.8
- Zero failed searches
- 100% test coverage

---

## Claude Code Execution Instructions

**IMPORTANT:** Follow the exact patterns in stacks/nextjs-supabase/examples/pgvector-rag-pattern.ts

**Proactively** handle edge cases like:
- Empty search results
- Failed embedding generation
- Rate limiting from OpenAI
- Large document processing

1. First set up the database schema
2. Implement the document service
3. Create API routes
4. Build UI components
5. Run validation tests