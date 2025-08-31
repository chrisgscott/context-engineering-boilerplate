// RAG (Retrieval Augmented Generation) Pattern with Supabase pgvector

// ============================================
// 1. Database Schema (run in Supabase SQL editor)
// ============================================
/*
-- Enable pgvector extension
CREATE EXTENSION IF NOT EXISTS vector;

-- Create documents table with embeddings
CREATE TABLE documents (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title TEXT NOT NULL,
  content TEXT NOT NULL,
  metadata JSONB DEFAULT '{}',
  embedding vector(1536), -- OpenAI ada-002 dimension
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Create index for fast similarity search
CREATE INDEX documents_embedding_idx ON documents 
USING ivfflat (embedding vector_cosine_ops)
WITH (lists = 100);

-- Function for similarity search
CREATE OR REPLACE FUNCTION match_documents(
  query_embedding vector(1536),
  match_threshold float DEFAULT 0.7,
  match_count int DEFAULT 10
)
RETURNS TABLE (
  id uuid,
  title text,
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
    documents.title,
    documents.content,
    documents.metadata,
    1 - (documents.embedding <=> query_embedding) as similarity
  FROM documents
  WHERE 1 - (documents.embedding <=> query_embedding) > match_threshold
  ORDER BY documents.embedding <=> query_embedding
  LIMIT match_count;
END;
$$;

-- Function for hybrid search (keyword + vector)
CREATE OR REPLACE FUNCTION hybrid_search(
  query_embedding vector(1536),
  query_text text,
  match_threshold float DEFAULT 0.7,
  match_count int DEFAULT 10
)
RETURNS TABLE (
  id uuid,
  title text,
  content text,
  metadata jsonb,
  similarity float,
  rank float
)
LANGUAGE plpgsql
AS $$
BEGIN
  RETURN QUERY
  WITH semantic_search AS (
    SELECT
      documents.id,
      documents.title,
      documents.content,
      documents.metadata,
      1 - (documents.embedding <=> query_embedding) as similarity
    FROM documents
    WHERE 1 - (documents.embedding <=> query_embedding) > match_threshold
    ORDER BY documents.embedding <=> query_embedding
    LIMIT match_count * 2
  ),
  keyword_search AS (
    SELECT
      documents.id,
      documents.title,
      documents.content,
      documents.metadata,
      ts_rank(
        to_tsvector('english', documents.content),
        plainto_tsquery('english', query_text)
      ) as rank
    FROM documents
    WHERE to_tsvector('english', documents.content) @@ plainto_tsquery('english', query_text)
    ORDER BY rank DESC
    LIMIT match_count * 2
  )
  SELECT
    COALESCE(s.id, k.id) as id,
    COALESCE(s.title, k.title) as title,
    COALESCE(s.content, k.content) as content,
    COALESCE(s.metadata, k.metadata) as metadata,
    COALESCE(s.similarity, 0) as similarity,
    COALESCE(k.rank, 0) as rank
  FROM semantic_search s
  FULL OUTER JOIN keyword_search k ON s.id = k.id
  ORDER BY (COALESCE(s.similarity, 0) * 0.7 + COALESCE(k.rank, 0) * 0.3) DESC
  LIMIT match_count;
END;
$$;
*/

// ============================================
// 2. Document Ingestion Service
// ============================================
// lib/services/document-service.ts

import { createServerClient } from '@/lib/supabase/server'
import OpenAI from 'openai'

const openai = new OpenAI({
  apiKey: process.env.OPENAI_API_KEY!,
})

export class DocumentService {
  private supabase = createServerClient()
  
  /**
   * Ingest a document with automatic chunking and embedding
   */
  async ingestDocument(
    title: string,
    content: string,
    metadata: Record<string, any> = {}
  ) {
    // Split content into chunks (with overlap)
    const chunks = this.chunkText(content, 1000, 200)
    
    const documents = await Promise.all(
      chunks.map(async (chunk, index) => {
        // Generate embedding for chunk
        const embedding = await this.generateEmbedding(chunk.text)
        
        return {
          title: `${title} - Part ${index + 1}`,
          content: chunk.text,
          metadata: {
            ...metadata,
            chunk_index: index,
            chunk_total: chunks.length,
            start_index: chunk.start,
            end_index: chunk.end,
          },
          embedding,
        }
      })
    )
    
    // Batch insert documents
    const { error } = await this.supabase
      .from('documents')
      .insert(documents)
    
    if (error) throw error
    
    return documents.length
  }
  
  /**
   * Generate embedding using OpenAI
   */
  async generateEmbedding(text: string): Promise<number[]> {
    const response = await openai.embeddings.create({
      model: 'text-embedding-ada-002',
      input: text,
    })
    
    return response.data[0].embedding
  }
  
  /**
   * Chunk text with overlap for better context preservation
   */
  private chunkText(
    text: string,
    chunkSize: number = 1000,
    overlap: number = 200
  ): Array<{ text: string; start: number; end: number }> {
    const chunks: Array<{ text: string; start: number; end: number }> = []
    let start = 0
    
    while (start < text.length) {
      const end = Math.min(start + chunkSize, text.length)
      chunks.push({
        text: text.slice(start, end),
        start,
        end,
      })
      start += chunkSize - overlap
    }
    
    return chunks
  }
  
  /**
   * Search documents using vector similarity
   */
  async searchDocuments(
    query: string,
    options: {
      matchThreshold?: number
      matchCount?: number
      filter?: Record<string, any>
    } = {}
  ) {
    const { matchThreshold = 0.7, matchCount = 10, filter } = options
    
    // Generate query embedding
    const queryEmbedding = await this.generateEmbedding(query)
    
    // Perform similarity search
    let queryBuilder = this.supabase.rpc('match_documents', {
      query_embedding: queryEmbedding,
      match_threshold: matchThreshold,
      match_count: matchCount,
    })
    
    // Apply metadata filters if provided
    if (filter) {
      Object.entries(filter).forEach(([key, value]) => {
        queryBuilder = queryBuilder.filter(`metadata->${key}`, 'eq', value)
      })
    }
    
    const { data, error } = await queryBuilder
    
    if (error) throw error
    
    return data
  }
  
  /**
   * Hybrid search combining vector and keyword search
   */
  async hybridSearch(
    query: string,
    options: {
      matchThreshold?: number
      matchCount?: number
    } = {}
  ) {
    const { matchThreshold = 0.7, matchCount = 10 } = options
    
    // Generate query embedding
    const queryEmbedding = await this.generateEmbedding(query)
    
    const { data, error } = await this.supabase.rpc('hybrid_search', {
      query_embedding: queryEmbedding,
      query_text: query,
      match_threshold: matchThreshold,
      match_count: matchCount,
    })
    
    if (error) throw error
    
    return data
  }
}

// ============================================
// 3. RAG Chat API Route
// ============================================
// app/api/chat/route.ts

import { DocumentService } from '@/lib/services/document-service'
import { createServerClient } from '@/lib/supabase/server'
import OpenAI from 'openai'
import { OpenAIStream, StreamingTextResponse } from 'ai'

const openai = new OpenAI({
  apiKey: process.env.OPENAI_API_KEY!,
})

export async function POST(req: Request) {
  const supabase = createServerClient()
  
  // Check authentication
  const { data: { user } } = await supabase.auth.getUser()
  if (!user) {
    return new Response('Unauthorized', { status: 401 })
  }
  
  const { messages, useRAG = true } = await req.json()
  const lastMessage = messages[messages.length - 1].content
  
  let contextMessages = messages
  
  // If RAG is enabled, retrieve relevant context
  if (useRAG) {
    const docService = new DocumentService()
    
    // Search for relevant documents
    const relevantDocs = await docService.hybridSearch(lastMessage, {
      matchCount: 5,
      matchThreshold: 0.75,
    })
    
    // Build context from retrieved documents
    if (relevantDocs && relevantDocs.length > 0) {
      const context = relevantDocs
        .map(doc => `[${doc.title}]\n${doc.content}`)
        .join('\n\n---\n\n')
      
      // Inject context into the conversation
      contextMessages = [
        {
          role: 'system',
          content: `You are a helpful assistant with access to a knowledge base. 
          Use the following context to answer questions:
          
          ${context}
          
          If the context doesn't contain relevant information, you can use your general knowledge.
          Always cite sources when using information from the context.`,
        },
        ...messages,
      ]
    }
  }
  
  // Create chat completion with streaming
  const response = await openai.chat.completions.create({
    model: 'gpt-4-turbo-preview',
    messages: contextMessages,
    temperature: 0.7,
    stream: true,
  })
  
  // Convert to stream
  const stream = OpenAIStream(response, {
    async onCompletion(completion) {
      // Log usage for analytics
      await supabase.from('chat_logs').insert({
        user_id: user.id,
        messages: messages,
        completion: completion,
        used_rag: useRAG,
        created_at: new Date(),
      })
    },
  })
  
  return new StreamingTextResponse(stream)
}

// ============================================
// 4. React Hook for RAG Chat
// ============================================
// hooks/use-rag-chat.ts

import { useChat } from 'ai/react'
import { useState } from 'react'

export function useRAGChat() {
  const [useRAG, setUseRAG] = useState(true)
  
  const chat = useChat({
    api: '/api/chat',
    body: {
      useRAG,
    },
  })
  
  return {
    ...chat,
    useRAG,
    setUseRAG,
  }
}

// ============================================
// 5. Document Upload Component
// ============================================
// components/document-upload.tsx

'use client'

import { useState } from 'react'
import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import { Textarea } from '@/components/ui/textarea'
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card'
import { Alert, AlertDescription } from '@/components/ui/alert'
import { Icons } from '@/components/icons'

export function DocumentUpload() {
  const [isLoading, setIsLoading] = useState(false)
  const [message, setMessage] = useState<{ type: 'success' | 'error'; text: string } | null>(null)
  
  async function handleSubmit(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault()
    setIsLoading(true)
    setMessage(null)
    
    const formData = new FormData(e.currentTarget)
    const title = formData.get('title') as string
    const content = formData.get('content') as string
    const file = formData.get('file') as File
    
    try {
      let documentContent = content
      
      // If file is uploaded, read its content
      if (file && file.size > 0) {
        documentContent = await file.text()
      }
      
      const response = await fetch('/api/documents/ingest', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          title,
          content: documentContent,
          metadata: {
            source: file ? 'file' : 'manual',
            filename: file?.name,
          },
        }),
      })
      
      if (!response.ok) throw new Error('Failed to upload document')
      
      const data = await response.json()
      setMessage({
        type: 'success',
        text: `Document ingested successfully! Created ${data.chunks} chunks.`,
      })
      
      // Reset form
      e.currentTarget.reset()
    } catch (error) {
      setMessage({
        type: 'error',
        text: error instanceof Error ? error.message : 'Failed to upload document',
      })
    } finally {
      setIsLoading(false)
    }
  }
  
  return (
    <Card>
      <CardHeader>
        <CardTitle>Upload Document</CardTitle>
        <CardDescription>
          Add documents to your knowledge base for RAG-powered search
        </CardDescription>
      </CardHeader>
      <CardContent>
        <form onSubmit={handleSubmit} className="space-y-4">
          {message && (
            <Alert variant={message.type === 'error' ? 'destructive' : 'default'}>
              <AlertDescription>{message.text}</AlertDescription>
            </Alert>
          )}
          
          <div className="space-y-2">
            <Label htmlFor="title">Document Title</Label>
            <Input
              id="title"
              name="title"
              placeholder="e.g., Product Documentation"
              required
              disabled={isLoading}
            />
          </div>
          
          <div className="space-y-2">
            <Label htmlFor="file">Upload File (optional)</Label>
            <Input
              id="file"
              name="file"
              type="file"
              accept=".txt,.md,.json"
              disabled={isLoading}
            />
          </div>
          
          <div className="space-y-2">
            <Label htmlFor="content">Or Paste Content</Label>
            <Textarea
              id="content"
              name="content"
              placeholder="Paste your document content here..."
              rows={10}
              disabled={isLoading}
            />
          </div>
          
          <Button type="submit" disabled={isLoading}>
            {isLoading && <Icons.spinner className="mr-2 h-4 w-4 animate-spin" />}
            Ingest Document
          </Button>
        </form>
      </CardContent>
    </Card>
  )
}