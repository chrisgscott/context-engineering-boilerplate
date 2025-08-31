# Initial Requirements - RAG-Powered Search

## FEATURE
Build a RAG-powered search system that allows users to search through uploaded documents using semantic similarity and get AI-generated answers based on the retrieved context.

## EXAMPLES

### Similar Implementation
- `stacks/nextjs-supabase/examples/pgvector-rag-pattern.ts` - Complete RAG implementation
- `stacks/nextjs-supabase/examples/supabase-auth-flow.tsx` - Auth patterns to follow

### Document Processing Pattern
```typescript
// Follow this chunking approach from pgvector-rag-pattern.ts
private chunkText(
  text: string,
  chunkSize: number = 1000,
  overlap: number = 200
): Array<{ text: string; start: number; end: number }> {
  // Implementation with overlap for context preservation
}
```

### Search UI Pattern
```tsx
// Use ShadCN/UI components like in supabase-auth-flow.tsx
<Card>
  <CardHeader>
    <CardTitle>Search Documents</CardTitle>
  </CardHeader>
  <CardContent>
    <Input placeholder="Ask a question..." />
    <Button>Search</Button>
  </CardContent>
</Card>
```

## DOCUMENTATION

### External Libraries
- OpenAI Embeddings: https://platform.openai.com/docs/guides/embeddings
- pgvector: https://github.com/pgvector/pgvector
- Vercel AI SDK: https://sdk.vercel.ai/docs

### Internal Standards
- Supabase patterns: `stacks/nextjs-supabase/CLAUDE.md`
- Component patterns: Use existing ShadCN/UI components
- Error handling: Follow patterns in auth flow example

## OTHER CONSIDERATIONS

### Performance Requirements
- Search latency < 200ms
- Support documents up to 100MB
- Handle 50 concurrent searches

### Security Requirements
- Validate file uploads (text, PDF, markdown only)
- Implement rate limiting (10 searches/minute)
- Sanitize search queries
- Use RLS for document access control

### Integration Points
- Supabase for storage and vector search
- OpenAI for embeddings (text-embedding-ada-002)
- n8n for document processing workflows (optional)
- CrewAI for enhanced search agents (optional)

### Constraints
- Use existing Supabase client setup
- Follow Next.js 15 server component patterns
- Maintain existing auth flow
- Use pgvector for all similarity searches

### Success Criteria
- [ ] Documents can be uploaded and processed
- [ ] Search returns relevant results
- [ ] Chat interface provides contextual answers
- [ ] All tests pass
- [ ] Performance benchmarks met

---

## Notes for Claude Code

**IMPORTANT:** Use the exact patterns from `stacks/nextjs-supabase/examples/pgvector-rag-pattern.ts`

**Proactively** implement:
- Progress indicators for document processing
- Empty state handling
- Error recovery mechanisms
- Search result caching

Start by reviewing the pgvector-rag-pattern.ts file thoroughly before implementation.