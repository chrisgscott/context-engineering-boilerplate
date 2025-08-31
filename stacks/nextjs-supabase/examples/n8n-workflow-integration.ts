// n8n Workflow Integration Patterns for Next.js + Supabase

// ============================================
// 1. n8n Webhook Handler (app/api/n8n/webhook/route.ts)
// ============================================
import { createServerClient } from '@/lib/supabase/server'
import { headers } from 'next/headers'
import { NextResponse } from 'next/server'
import crypto from 'crypto'

// Webhook security verification
function verifyWebhookSignature(
  payload: string,
  signature: string,
  secret: string
): boolean {
  const hmac = crypto.createHmac('sha256', secret)
  hmac.update(payload)
  const calculatedSignature = hmac.digest('hex')
  return crypto.timingSafeEqual(
    Buffer.from(signature),
    Buffer.from(calculatedSignature)
  )
}

export async function POST(req: Request) {
  const supabase = createServerClient()
  const headersList = headers()
  
  // Get webhook headers
  const webhookId = headersList.get('x-n8n-webhook-id')
  const signature = headersList.get('x-n8n-signature')
  const workflowId = headersList.get('x-n8n-workflow-id')
  const executionId = headersList.get('x-n8n-execution-id')
  
  // Get raw body for signature verification
  const rawBody = await req.text()
  
  // Verify webhook authenticity
  if (process.env.N8N_WEBHOOK_SECRET && signature) {
    const isValid = verifyWebhookSignature(
      rawBody,
      signature,
      process.env.N8N_WEBHOOK_SECRET
    )
    
    if (!isValid) {
      return NextResponse.json(
        { error: 'Invalid webhook signature' },
        { status: 401 }
      )
    }
  }
  
  // Parse webhook data
  let data: any
  try {
    data = JSON.parse(rawBody)
  } catch (error) {
    return NextResponse.json(
      { error: 'Invalid JSON payload' },
      { status: 400 }
    )
  }
  
  // Store webhook event
  const { error: logError } = await supabase
    .from('n8n_webhook_logs')
    .insert({
      webhook_id: webhookId,
      workflow_id: workflowId,
      execution_id: executionId,
      payload: data,
      headers: Object.fromEntries(headersList.entries()),
      processed_at: new Date().toISOString()
    })
  
  if (logError) {
    console.error('Failed to log webhook:', logError)
  }
  
  // Route to specific handlers based on workflow or webhook ID
  try {
    const result = await handleWebhookByType(data, {
      webhookId,
      workflowId,
      executionId,
      supabase
    })
    
    return NextResponse.json(result)
  } catch (error) {
    console.error('Webhook processing error:', error)
    return NextResponse.json(
      { error: 'Failed to process webhook' },
      { status: 500 }
    )
  }
}

// Route webhooks to specific handlers
async function handleWebhookByType(
  data: any,
  context: {
    webhookId: string | null
    workflowId: string | null
    executionId: string | null
    supabase: any
  }
) {
  const { webhookId, supabase } = context
  
  // Map webhook IDs to handlers
  const handlers: Record<string, (data: any, ctx: any) => Promise<any>> = {
    'user-signup': handleUserSignup,
    'payment-success': handlePaymentSuccess,
    'content-published': handleContentPublished,
    'data-sync': handleDataSync,
    'ai-task-complete': handleAITaskComplete,
  }
  
  const handler = webhookId ? handlers[webhookId] : null
  
  if (handler) {
    return await handler(data, context)
  }
  
  // Default handler
  return { 
    success: true, 
    message: 'Webhook received',
    webhookId 
  }
}

// ============================================
// 2. Specific Webhook Handlers
// ============================================

async function handleUserSignup(data: any, context: any) {
  const { supabase } = context
  const { email, name, metadata } = data
  
  // Create user profile
  const { data: profile, error } = await supabase
    .from('profiles')
    .insert({
      email,
      full_name: name,
      metadata,
      onboarding_status: 'pending',
      created_at: new Date().toISOString()
    })
    .select()
    .single()
  
  if (error) throw error
  
  // Trigger onboarding workflow
  await triggerN8nWorkflow('onboarding-flow', {
    profileId: profile.id,
    email,
    name
  })
  
  return { 
    success: true, 
    profileId: profile.id 
  }
}

async function handlePaymentSuccess(data: any, context: any) {
  const { supabase } = context
  const { customerId, amount, subscriptionId, planId } = data
  
  // Update subscription status
  const { error } = await supabase
    .from('subscriptions')
    .upsert({
      customer_id: customerId,
      subscription_id: subscriptionId,
      plan_id: planId,
      status: 'active',
      amount,
      updated_at: new Date().toISOString()
    })
  
  if (error) throw error
  
  // Send confirmation email via n8n
  await triggerN8nWorkflow('payment-confirmation', {
    customerId,
    amount,
    planId
  })
  
  return { 
    success: true, 
    subscription: 'activated' 
  }
}

async function handleContentPublished(data: any, context: any) {
  const { supabase } = context
  const { contentId, title, content, authorId } = data
  
  // Store content
  const { data: post, error } = await supabase
    .from('posts')
    .insert({
      id: contentId,
      title,
      content,
      author_id: authorId,
      status: 'published',
      published_at: new Date().toISOString()
    })
    .select()
    .single()
  
  if (error) throw error
  
  // Generate embedding for search
  await generateAndStoreEmbedding(post.id, content)
  
  // Trigger distribution workflow
  await triggerN8nWorkflow('content-distribution', {
    postId: post.id,
    title,
    authorId
  })
  
  return { 
    success: true, 
    postId: post.id 
  }
}

async function handleDataSync(data: any, context: any) {
  const { supabase } = context
  const { source, records, syncType } = data
  
  // Batch upsert records
  const { error } = await supabase
    .from(`sync_${source}`)
    .upsert(records, {
      onConflict: 'external_id'
    })
  
  if (error) throw error
  
  // Log sync operation
  await supabase
    .from('sync_logs')
    .insert({
      source,
      sync_type: syncType,
      record_count: records.length,
      status: 'completed',
      synced_at: new Date().toISOString()
    })
  
  return { 
    success: true, 
    recordsProcessed: records.length 
  }
}

async function handleAITaskComplete(data: any, context: any) {
  const { supabase } = context
  const { taskId, result, model, usage } = data
  
  // Update task status
  const { error } = await supabase
    .from('ai_tasks')
    .update({
      status: 'completed',
      result,
      model,
      usage,
      completed_at: new Date().toISOString()
    })
    .eq('id', taskId)
  
  if (error) throw error
  
  // Notify user
  await triggerN8nWorkflow('task-notification', {
    taskId,
    status: 'completed'
  })
  
  return { 
    success: true, 
    taskId 
  }
}

// ============================================
// 3. n8n Workflow Trigger Service
// ============================================
// lib/services/n8n-service.ts

export class N8nService {
  private baseUrl: string
  private apiKey: string
  
  constructor() {
    this.baseUrl = process.env.N8N_BASE_URL || 'http://localhost:5678'
    this.apiKey = process.env.N8N_API_KEY || ''
  }
  
  /**
   * Trigger a workflow via webhook
   */
  async triggerWebhook(
    webhookPath: string,
    data: any,
    options: {
      method?: 'GET' | 'POST' | 'PUT' | 'DELETE'
      headers?: Record<string, string>
    } = {}
  ) {
    const { method = 'POST', headers = {} } = options
    
    const response = await fetch(
      `${this.baseUrl}/webhook/${webhookPath}`,
      {
        method,
        headers: {
          'Content-Type': 'application/json',
          ...headers
        },
        body: method !== 'GET' ? JSON.stringify(data) : undefined
      }
    )
    
    if (!response.ok) {
      throw new Error(`n8n webhook failed: ${response.statusText}`)
    }
    
    return response.json()
  }
  
  /**
   * Trigger a workflow via API
   */
  async triggerWorkflow(workflowId: string, data: any) {
    const response = await fetch(
      `${this.baseUrl}/api/v1/workflows/${workflowId}/execute`,
      {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'X-N8N-API-KEY': this.apiKey
        },
        body: JSON.stringify({ data })
      }
    )
    
    if (!response.ok) {
      throw new Error(`n8n API failed: ${response.statusText}`)
    }
    
    return response.json()
  }
  
  /**
   * Get workflow execution status
   */
  async getExecutionStatus(executionId: string) {
    const response = await fetch(
      `${this.baseUrl}/api/v1/executions/${executionId}`,
      {
        headers: {
          'X-N8N-API-KEY': this.apiKey
        }
      }
    )
    
    if (!response.ok) {
      throw new Error(`Failed to get execution status: ${response.statusText}`)
    }
    
    return response.json()
  }
  
  /**
   * Wait for workflow completion
   */
  async waitForCompletion(
    executionId: string,
    options: {
      timeout?: number
      pollInterval?: number
    } = {}
  ) {
    const { timeout = 30000, pollInterval = 1000 } = options
    const startTime = Date.now()
    
    while (Date.now() - startTime < timeout) {
      const status = await this.getExecutionStatus(executionId)
      
      if (status.finished) {
        return status
      }
      
      if (status.stoppedAt) {
        throw new Error(`Workflow execution stopped: ${status.error}`)
      }
      
      await new Promise(resolve => setTimeout(resolve, pollInterval))
    }
    
    throw new Error('Workflow execution timeout')
  }
}

// Helper function for use in webhook handlers
async function triggerN8nWorkflow(workflowName: string, data: any) {
  const n8n = new N8nService()
  return n8n.triggerWebhook(workflowName, data)
}

// ============================================
// 4. React Hook for n8n Workflows
// ============================================
// hooks/use-n8n-workflow.ts

import { useState, useCallback } from 'react'
import { toast } from '@/components/ui/use-toast'

interface WorkflowOptions {
  onSuccess?: (data: any) => void
  onError?: (error: Error) => void
  waitForCompletion?: boolean
}

export function useN8nWorkflow(workflowName: string, options: WorkflowOptions = {}) {
  const [isLoading, setIsLoading] = useState(false)
  const [data, setData] = useState<any>(null)
  const [error, setError] = useState<Error | null>(null)
  
  const trigger = useCallback(async (payload: any) => {
    setIsLoading(true)
    setError(null)
    
    try {
      const response = await fetch('/api/n8n/trigger', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          workflow: workflowName,
          data: payload,
          waitForCompletion: options.waitForCompletion
        })
      })
      
      if (!response.ok) {
        throw new Error('Failed to trigger workflow')
      }
      
      const result = await response.json()
      setData(result)
      
      if (options.onSuccess) {
        options.onSuccess(result)
      }
      
      toast({
        title: 'Workflow triggered',
        description: `${workflowName} has been executed successfully`
      })
      
      return result
    } catch (err) {
      const error = err as Error
      setError(error)
      
      if (options.onError) {
        options.onError(error)
      }
      
      toast({
        title: 'Workflow failed',
        description: error.message,
        variant: 'destructive'
      })
      
      throw error
    } finally {
      setIsLoading(false)
    }
  }, [workflowName, options])
  
  return {
    trigger,
    isLoading,
    data,
    error
  }
}

// ============================================
// 5. Example Component Using n8n
// ============================================
// components/workflow-trigger.tsx

'use client'

import { useState } from 'react'
import { useN8nWorkflow } from '@/hooks/use-n8n-workflow'
import { Button } from '@/components/ui/button'
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import { Icons } from '@/components/icons'

export function WorkflowTrigger() {
  const [email, setEmail] = useState('')
  const [name, setName] = useState('')
  
  const { trigger, isLoading } = useN8nWorkflow('user-onboarding', {
    onSuccess: (data) => {
      console.log('Onboarding started:', data)
      // Reset form
      setEmail('')
      setName('')
    }
  })
  
  async function handleSubmit(e: React.FormEvent) {
    e.preventDefault()
    await trigger({ email, name })
  }
  
  return (
    <Card>
      <CardHeader>
        <CardTitle>Start Onboarding Workflow</CardTitle>
        <CardDescription>
          Trigger an n8n workflow to onboard a new user
        </CardDescription>
      </CardHeader>
      <CardContent>
        <form onSubmit={handleSubmit} className="space-y-4">
          <div className="space-y-2">
            <Label htmlFor="email">Email</Label>
            <Input
              id="email"
              type="email"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              required
              disabled={isLoading}
            />
          </div>
          
          <div className="space-y-2">
            <Label htmlFor="name">Name</Label>
            <Input
              id="name"
              value={name}
              onChange={(e) => setName(e.target.value)}
              required
              disabled={isLoading}
            />
          </div>
          
          <Button type="submit" disabled={isLoading}>
            {isLoading && <Icons.spinner className="mr-2 h-4 w-4 animate-spin" />}
            Start Onboarding
          </Button>
        </form>
      </CardContent>
    </Card>
  )
}

// ============================================
// 6. Database Schema for n8n Integration
// ============================================
/*
-- Run in Supabase SQL editor

-- Webhook logs table
CREATE TABLE n8n_webhook_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  webhook_id TEXT,
  workflow_id TEXT,
  execution_id TEXT,
  payload JSONB NOT NULL,
  headers JSONB,
  processed_at TIMESTAMPTZ DEFAULT NOW(),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Workflow executions tracking
CREATE TABLE n8n_executions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  workflow_name TEXT NOT NULL,
  execution_id TEXT,
  status TEXT CHECK (status IN ('pending', 'running', 'completed', 'failed')),
  input_data JSONB,
  output_data JSONB,
  error TEXT,
  started_at TIMESTAMPTZ DEFAULT NOW(),
  completed_at TIMESTAMPTZ
);

-- Sync logs for data synchronization
CREATE TABLE sync_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  source TEXT NOT NULL,
  sync_type TEXT NOT NULL,
  record_count INTEGER,
  status TEXT CHECK (status IN ('pending', 'running', 'completed', 'failed')),
  error TEXT,
  synced_at TIMESTAMPTZ DEFAULT NOW()
);

-- Create indexes
CREATE INDEX n8n_webhook_logs_webhook_idx ON n8n_webhook_logs(webhook_id);
CREATE INDEX n8n_webhook_logs_workflow_idx ON n8n_webhook_logs(workflow_id);
CREATE INDEX n8n_executions_status_idx ON n8n_executions(status);
CREATE INDEX sync_logs_source_idx ON sync_logs(source);

-- Enable RLS
ALTER TABLE n8n_webhook_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE n8n_executions ENABLE ROW LEVEL SECURITY;
ALTER TABLE sync_logs ENABLE ROW LEVEL SECURITY;

-- Policies (adjust based on your needs)
CREATE POLICY "Service role full access" ON n8n_webhook_logs
  FOR ALL USING (true);

CREATE POLICY "Users can view own executions" ON n8n_executions
  FOR SELECT USING (auth.uid() IS NOT NULL);
*/