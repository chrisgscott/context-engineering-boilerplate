# CrewAI Integration Patterns for Next.js + Supabase Stack

"""
This module demonstrates how to integrate CrewAI agents with your Next.js app
via API routes, including Supabase for storing agent results and conversations.
"""

# ============================================
# 1. Base Agent Configuration
# ============================================
# lib/crew/config.py

from crewai import Agent, Task, Crew, Process
from langchain_openai import ChatOpenAI
from langchain.tools import DuckDuckGoSearchRun, Tool
from typing import List, Dict, Any
import os
from supabase import create_client, Client
import json

# Initialize Supabase client
supabase: Client = create_client(
    os.environ.get("NEXT_PUBLIC_SUPABASE_URL"),
    os.environ.get("SUPABASE_SERVICE_ROLE_KEY")  # Use service role for server-side
)

# Initialize LLM
llm = ChatOpenAI(
    model="gpt-4-turbo-preview",
    temperature=0.7,
    api_key=os.environ.get("OPENAI_API_KEY")
)

# ============================================
# 2. Custom Tools with Supabase Integration
# ============================================
# lib/crew/tools/database_tools.py

class SupabaseSearchTool:
    """Tool for searching your Supabase database"""
    
    def __init__(self, supabase_client: Client):
        self.supabase = supabase_client
    
    def search_documents(self, query: str, limit: int = 5) -> str:
        """Search documents using pgvector similarity"""
        try:
            # This assumes you have the match_documents function from pgvector example
            result = self.supabase.rpc(
                'match_documents',
                {
                    'query_text': query,
                    'match_count': limit
                }
            ).execute()
            
            if result.data:
                docs = [f"Title: {doc['title']}\nContent: {doc['content'][:200]}..." 
                       for doc in result.data]
                return "\n\n".join(docs)
            return "No relevant documents found."
        except Exception as e:
            return f"Error searching documents: {str(e)}"

class SupabaseMemoryTool:
    """Tool for storing and retrieving agent memory"""
    
    def __init__(self, supabase_client: Client):
        self.supabase = supabase_client
    
    def store_memory(self, agent_name: str, memory_type: str, content: Dict) -> str:
        """Store agent memory in Supabase"""
        try:
            result = self.supabase.table('agent_memories').insert({
                'agent_name': agent_name,
                'memory_type': memory_type,
                'content': content,
                'created_at': 'now()'
            }).execute()
            return f"Memory stored successfully with ID: {result.data[0]['id']}"
        except Exception as e:
            return f"Error storing memory: {str(e)}"
    
    def retrieve_memory(self, agent_name: str, memory_type: str = None) -> str:
        """Retrieve agent memories from Supabase"""
        try:
            query = self.supabase.table('agent_memories').select('*').eq('agent_name', agent_name)
            if memory_type:
                query = query.eq('memory_type', memory_type)
            
            result = query.order('created_at', desc=True).limit(10).execute()
            
            if result.data:
                memories = [f"{mem['memory_type']}: {json.dumps(mem['content'])}" 
                          for mem in result.data]
                return "\n".join(memories)
            return "No memories found."
        except Exception as e:
            return f"Error retrieving memory: {str(e)}"

# ============================================
# 3. Specialized Agents
# ============================================
# lib/crew/agents/specialized_agents.py

class ResearchAgent:
    """Agent specialized in research and analysis"""
    
    def __init__(self, supabase_client: Client):
        self.search_tool = DuckDuckGoSearchRun()
        self.db_search = SupabaseSearchTool(supabase_client)
        self.memory = SupabaseMemoryTool(supabase_client)
        
        # Create tools
        self.tools = [
            Tool(
                name="Web Search",
                func=self.search_tool.run,
                description="Search the web for current information"
            ),
            Tool(
                name="Database Search",
                func=self.db_search.search_documents,
                description="Search internal knowledge base"
            ),
            Tool(
                name="Store Memory",
                func=lambda x: self.memory.store_memory("researcher", "finding", {"content": x}),
                description="Store important findings"
            )
        ]
        
        self.agent = Agent(
            role='Senior Research Analyst',
            goal='Provide comprehensive research and analysis',
            backstory="""You are an expert researcher with years of experience in 
                      finding and analyzing information from multiple sources.""",
            tools=self.tools,
            llm=llm,
            verbose=True,
            allow_delegation=False
        )
    
    def create_task(self, description: str) -> Task:
        return Task(
            description=description,
            agent=self.agent,
            expected_output="Detailed research report with sources and key findings"
        )

class ContentAgent:
    """Agent specialized in content creation"""
    
    def __init__(self, supabase_client: Client):
        self.memory = SupabaseMemoryTool(supabase_client)
        
        self.tools = [
            Tool(
                name="Retrieve Context",
                func=lambda x: self.memory.retrieve_memory("researcher", "finding"),
                description="Get research findings from memory"
            )
        ]
        
        self.agent = Agent(
            role='Content Creator',
            goal='Create engaging and informative content',
            backstory="""You are a skilled content creator who transforms research 
                      into compelling narratives.""",
            tools=self.tools,
            llm=llm,
            verbose=True
        )
    
    def create_task(self, content_type: str, topic: str) -> Task:
        return Task(
            description=f"Create {content_type} about {topic}",
            agent=self.agent,
            expected_output=f"Well-structured {content_type} ready for publication"
        )

class QAAgent:
    """Agent specialized in quality assurance and fact-checking"""
    
    def __init__(self, supabase_client: Client):
        self.db_search = SupabaseSearchTool(supabase_client)
        
        self.tools = [
            Tool(
                name="Verify Facts",
                func=self.db_search.search_documents,
                description="Verify facts against knowledge base"
            )
        ]
        
        self.agent = Agent(
            role='Quality Assurance Specialist',
            goal='Ensure accuracy and quality of content',
            backstory="""You are a meticulous QA specialist who ensures all content 
                      meets the highest standards.""",
            tools=self.tools,
            llm=llm,
            verbose=True
        )
    
    def create_task(self, content: str) -> Task:
        return Task(
            description=f"Review and fact-check the following content: {content}",
            agent=self.agent,
            expected_output="QA report with verification status and suggested improvements"
        )

# ============================================
# 4. Crew Orchestration
# ============================================
# lib/crew/crews/content_crew.py

class ContentCreationCrew:
    """Crew for end-to-end content creation"""
    
    def __init__(self, supabase_client: Client):
        self.supabase = supabase_client
        self.researcher = ResearchAgent(supabase_client)
        self.content_creator = ContentAgent(supabase_client)
        self.qa_specialist = QAAgent(supabase_client)
    
    def create_content(
        self, 
        topic: str, 
        content_type: str = "blog post",
        user_id: str = None
    ) -> Dict[str, Any]:
        """Create content with full crew collaboration"""
        
        # Create tasks
        research_task = self.researcher.create_task(
            f"Research {topic} thoroughly, including latest trends and key insights"
        )
        
        content_task = self.content_creator.create_task(
            content_type, 
            topic
        )
        content_task.context = [research_task]  # Content depends on research
        
        qa_task = self.qa_specialist.create_task(
            f"The {content_type} about {topic}"
        )
        qa_task.context = [content_task]  # QA depends on content
        
        # Create crew
        crew = Crew(
            agents=[
                self.researcher.agent,
                self.content_creator.agent,
                self.qa_specialist.agent
            ],
            tasks=[research_task, content_task, qa_task],
            process=Process.sequential,
            verbose=True
        )
        
        # Execute crew
        result = crew.kickoff()
        
        # Store result in Supabase
        stored_result = self.supabase.table('crew_outputs').insert({
            'user_id': user_id,
            'topic': topic,
            'content_type': content_type,
            'research': research_task.output.raw_output if research_task.output else None,
            'content': content_task.output.raw_output if content_task.output else None,
            'qa_report': qa_task.output.raw_output if qa_task.output else None,
            'created_at': 'now()'
        }).execute()
        
        return {
            'id': stored_result.data[0]['id'],
            'research': research_task.output.raw_output,
            'content': content_task.output.raw_output,
            'qa_report': qa_task.output.raw_output,
            'full_output': result
        }

# ============================================
# 5. FastAPI Integration for Next.js
# ============================================
# api/crew_service.py

from fastapi import FastAPI, HTTPException, Depends
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import Optional
import uvicorn

app = FastAPI()

# CORS for Next.js
app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:3000"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

class ContentRequest(BaseModel):
    topic: str
    content_type: str = "blog post"
    user_id: Optional[str] = None

class AgentTaskRequest(BaseModel):
    agent_type: str  # "researcher", "content", "qa"
    task_description: str
    context: Optional[Dict] = None

@app.post("/api/crew/content")
async def create_content(request: ContentRequest):
    """Endpoint for content creation crew"""
    try:
        crew = ContentCreationCrew(supabase)
        result = crew.create_content(
            topic=request.topic,
            content_type=request.content_type,
            user_id=request.user_id
        )
        return {"success": True, "data": result}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.post("/api/crew/agent")
async def run_single_agent(request: AgentTaskRequest):
    """Endpoint for running individual agents"""
    try:
        if request.agent_type == "researcher":
            agent = ResearchAgent(supabase)
        elif request.agent_type == "content":
            agent = ContentAgent(supabase)
        elif request.agent_type == "qa":
            agent = QAAgent(supabase)
        else:
            raise ValueError(f"Unknown agent type: {request.agent_type}")
        
        task = agent.create_task(request.task_description)
        
        # Create single-agent crew
        crew = Crew(
            agents=[agent.agent],
            tasks=[task],
            process=Process.sequential
        )
        
        result = crew.kickoff()
        
        return {
            "success": True,
            "data": {
                "output": task.output.raw_output if task.output else result,
                "agent": request.agent_type
            }
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.get("/api/crew/history/{user_id}")
async def get_crew_history(user_id: str, limit: int = 10):
    """Get crew execution history for a user"""
    try:
        result = supabase.table('crew_outputs').select('*').eq(
            'user_id', user_id
        ).order('created_at', desc=True).limit(limit).execute()
        
        return {"success": True, "data": result.data}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

if __name__ == "__main__":
    uvicorn.run(app, host="0.0.0.0", port=8001)

# ============================================
# 6. Next.js API Route Wrapper
# ============================================
"""
// app/api/crew/route.ts
// This wraps the Python FastAPI service

export async function POST(req: Request) {
  const body = await req.json()
  const { action, ...params } = body
  
  // Forward to Python service
  const response = await fetch(`http://localhost:8001/api/crew/${action}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(params)
  })
  
  const data = await response.json()
  return Response.json(data)
}
"""

# ============================================
# 7. Database Schema for CrewAI
# ============================================
"""
-- Run in Supabase SQL editor

-- Agent memories table
CREATE TABLE agent_memories (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  agent_name TEXT NOT NULL,
  memory_type TEXT NOT NULL,
  content JSONB NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Crew outputs table
CREATE TABLE crew_outputs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users(id),
  topic TEXT NOT NULL,
  content_type TEXT NOT NULL,
  research TEXT,
  content TEXT,
  qa_report TEXT,
  metadata JSONB DEFAULT '{}',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Create indexes
CREATE INDEX agent_memories_agent_idx ON agent_memories(agent_name);
CREATE INDEX crew_outputs_user_idx ON crew_outputs(user_id);
"""