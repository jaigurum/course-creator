---
description: Build and deploy a multi-agent ADK system to Google Cloud Run
---

# ADK Multi-Agent Orchestration & Cloud Run Deployment

This workflow creates a multi-agent system using Google ADK with A2A protocol and deploys to Cloud Run.

## Prerequisites
- Python 3.10+
- `uv` package manager
- Google Cloud SDK (`gcloud`)
- API keys: GOOGLE_API_KEY, OPENROUTER_API_KEY (optional)

---

## Step 1: Project Structure

Create this directory structure for each agent:
```
project_name/
├── orchestrator/           # Main coordinator (Port 8000)
│   ├── app/
│   │   ├── __init__.py
│   │   ├── agent.py       # RemoteA2aAgent, LoopAgent, SequentialAgent
│   │   └── server.py      # FastAPI + A2A endpoint
│   ├── frontend/          # Optional web UI
│   ├── pyproject.toml
│   └── Dockerfile
├── agent_1/               # First worker agent (Port 8001)
│   ├── app/
│   │   ├── __init__.py
│   │   ├── agent.py       # Agent logic
│   │   └── server.py      # A2A server
│   ├── pyproject.toml
│   └── Dockerfile
├── agent_2/               # Second worker agent (Port 8002)
│   └── (same structure)
├── cloudbuild.yaml
├── deploy.sh
└── .gitignore
```

---

## Step 2: Agent pyproject.toml Template

// turbo
```toml
[project]
name = "agent-name"
version = "0.1.0"
requires-python = ">=3.10,<3.14"
dependencies = [
    "google-adk[extensions]>=1.16.0,<2.0.0",
    "a2a-sdk~=0.3.9",
    "fastapi~=0.115.8",
    "uvicorn~=0.34.0",
    "httpx>=0.25.0,<1.0.0",
]

[build-system]
requires = ["hatchling"]
build-backend = "hatchling.build"

[tool.hatch.build.targets.wheel]
packages = ["app"]
```

---

## Step 3: Agent Implementation (app/agent.py)

Key patterns for agent.py:

### For Worker Agents (Researcher, Judge, etc.)
```python
import os
from google.adk.agents import Agent
from google.adk.apps.app import App
from google.adk.models.lite_llm import LiteLlm  # For non-Gemini models

# Optional: Conditional auth for local dev
if not os.getenv("GOOGLE_CLOUD_PROJECT"):
    import google.auth
    _, project_id = google.auth.default()
else:
    project_id = os.getenv("GOOGLE_CLOUD_PROJECT")

os.environ.setdefault("GOOGLE_CLOUD_PROJECT", project_id)
os.environ.setdefault("GOOGLE_GENAI_USE_VERTEXAI", "False")

# For Gemini models:
root_agent = Agent(
    name="agent_name",
    model="gemini-2.5-flash",
    instruction="Your agent instructions here",
    tools=[your_tools],
)

# For OpenRouter/other models via LiteLLM:
root_agent = Agent(
    name="agent_name",
    model=LiteLlm(model="openrouter/model-name"),
    instruction="Your agent instructions here",
)

app = App(root_agent=root_agent, name="agent_app")
```

### For Orchestrator Agent
```python
from google.adk.agents import LoopAgent, SequentialAgent
from google.adk.agents.remote_a2a_agent import RemoteA2aAgent

# Connect to remote agents
researcher_url = os.environ.get("RESEARCHER_AGENT_CARD_URL", "http://localhost:8001/.well-known/agent.json")
researcher = RemoteA2aAgent(
    name="researcher",
    agent_card=researcher_url,
    description="Agent description",
)

# Create orchestration pipeline
research_loop = LoopAgent(
    name="research_loop",
    sub_agents=[researcher, judge, escalation_checker],
    max_iterations=3,
)

root_agent = SequentialAgent(
    name="pipeline",
    sub_agents=[research_loop, content_builder],
)
```

---

## Step 4: A2A Server (app/server.py)

Standard server template for all agents:
```python
from fastapi import FastAPI
from a2a.server.apps import A2AFastAPIApplication
from a2a.server.request_handlers import DefaultRequestHandler
from google.adk.a2a.executor.a2a_agent_executor import A2aAgentExecutor
from google.adk.runners import Runner

from app.agent import app as adk_app

runner = Runner(app=adk_app, ...)
request_handler = DefaultRequestHandler(agent_executor=A2aAgentExecutor(runner=runner), ...)

app = FastAPI()
# Add A2A routes and optional API endpoints
```

---

## Step 5: Dockerfile Template

// turbo
```dockerfile
FROM python:3.11-slim
WORKDIR /app
RUN pip install uv
COPY pyproject.toml .
COPY app/ app/
RUN uv sync
ENV PORT=8080
EXPOSE 8080
CMD ["sh", "-c", "uv run uvicorn app.server:app --host 0.0.0.0 --port $PORT"]
```

---

## Step 6: cloudbuild.yaml

// turbo
```yaml
steps:
  - name: 'gcr.io/cloud-builders/docker'
    args: ['build', '-t', 'gcr.io/$PROJECT_ID/agent-1:$COMMIT_SHA', './agent_1']
  - name: 'gcr.io/cloud-builders/docker'
    args: ['build', '-t', 'gcr.io/$PROJECT_ID/agent-2:$COMMIT_SHA', './agent_2']
  - name: 'gcr.io/cloud-builders/docker'
    args: ['build', '-t', 'gcr.io/$PROJECT_ID/orchestrator:$COMMIT_SHA', './orchestrator']
images:
  - 'gcr.io/$PROJECT_ID/agent-1:$COMMIT_SHA'
  - 'gcr.io/$PROJECT_ID/agent-2:$COMMIT_SHA'
  - 'gcr.io/$PROJECT_ID/orchestrator:$COMMIT_SHA'
```

---

## Step 7: Deploy to Cloud Run

// turbo-all
```bash
# Enable APIs
gcloud services enable run.googleapis.com cloudbuild.googleapis.com --project=$PROJECT_ID

# Build images
gcloud builds submit --config=cloudbuild.yaml --project=$PROJECT_ID --substitutions=COMMIT_SHA=latest

# Deploy each agent (set APP_URL for correct agent card URLs)
gcloud run deploy agent-1 \
    --image gcr.io/$PROJECT_ID/agent-1:latest \
    --region us-central1 \
    --allow-unauthenticated \
    --set-env-vars "APP_URL=https://agent-1-XXXXXXX.run.app,GOOGLE_API_KEY=$GOOGLE_API_KEY" \
    --min-instances=1 \
    --memory 512Mi \
    --project=$PROJECT_ID

# Deploy orchestrator with agent URLs
gcloud run deploy orchestrator \
    --image gcr.io/$PROJECT_ID/orchestrator:latest \
    --region us-central1 \
    --allow-unauthenticated \
    --set-env-vars "AGENT_1_URL=https://agent-1-XXX.run.app/.well-known/agent.json,AGENT_2_URL=..." \
    --min-instances=1 \
    --memory 1Gi \
    --timeout 600 \
    --project=$PROJECT_ID
```

---

## Key Points

1. **APP_URL env var** - Each agent must have APP_URL set to its public Cloud Run URL
2. **min-instances=1** - Prevents cold start connection timeouts between agents
3. **httpx dependency** - Required for RemoteA2aAgent HTTP calls
4. **LiteLlm wrapper** - Use for non-Gemini models (OpenRouter, Anthropic, etc.)
5. **Callbacks** - Use `after_agent_callback` to save agent outputs to session state

---

## Reference Implementation

See: https://github.com/jaigurum/course-creator
