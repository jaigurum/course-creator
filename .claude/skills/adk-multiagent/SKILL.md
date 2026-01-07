---
name: adk-multiagent-cloudrun
description: Build and deploy multi-agent AI systems using Google ADK with A2A protocol to Cloud Run. Use when creating distributed AI agents that communicate via A2A, need orchestration patterns (LoopAgent, SequentialAgent), or deploying AI microservices.
---

# ADK Multi-Agent Orchestration & Cloud Run Deployment

Build a production-ready multi-agent system using Google ADK with A2A protocol.

## Project Structure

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
├── agent_1/               # Worker agent (Port 8001)
│   ├── app/
│   │   ├── __init__.py
│   │   ├── agent.py
│   │   └── server.py
│   ├── pyproject.toml
│   └── Dockerfile
├── cloudbuild.yaml
├── deploy.sh
└── .gitignore
```

## Agent pyproject.toml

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

## Agent Patterns

### Worker Agent (app/agent.py)
```python
import os
from google.adk.agents import Agent
from google.adk.apps.app import App
from google.adk.models.lite_llm import LiteLlm  # For non-Gemini models

os.environ.setdefault("GOOGLE_GENAI_USE_VERTEXAI", "False")

# For Gemini:
root_agent = Agent(name="agent", model="gemini-2.5-flash", instruction="...")

# For OpenRouter via LiteLLM:
root_agent = Agent(name="agent", model=LiteLlm(model="openrouter/model-name"), instruction="...")

app = App(root_agent=root_agent, name="agent_app")
```

### Orchestrator Agent (app/agent.py)
```python
from google.adk.agents import LoopAgent, SequentialAgent
from google.adk.agents.remote_a2a_agent import RemoteA2aAgent

researcher = RemoteA2aAgent(
    name="researcher",
    agent_card=os.environ.get("RESEARCHER_URL", "http://localhost:8001/.well-known/agent.json"),
)

research_loop = LoopAgent(name="loop", sub_agents=[researcher, judge], max_iterations=3)
root_agent = SequentialAgent(name="pipeline", sub_agents=[research_loop, builder])
```

## Dockerfile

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

## Cloud Run Deployment

```bash
# Build images
gcloud builds submit --config=cloudbuild.yaml --project=$PROJECT_ID --substitutions=COMMIT_SHA=latest

# Deploy agent with APP_URL (critical for agent card)
gcloud run deploy agent-1 \
    --image gcr.io/$PROJECT_ID/agent-1:latest \
    --region us-central1 \
    --allow-unauthenticated \
    --set-env-vars "APP_URL=https://agent-1-XXX.run.app,GOOGLE_API_KEY=$GOOGLE_API_KEY" \
    --min-instances=1 \
    --project=$PROJECT_ID

# Deploy orchestrator with agent URLs
gcloud run deploy orchestrator \
    --image gcr.io/$PROJECT_ID/orchestrator:latest \
    --set-env-vars "AGENT_1_URL=https://agent-1-XXX.run.app/.well-known/agent.json" \
    --min-instances=1 \
    --timeout 600
```

## Key Configuration

| Setting | Purpose |
|---------|---------|
| `APP_URL` env var | Each agent must know its public URL for agent card |
| `min-instances=1` | Prevents cold start connection timeouts |
| `httpx` dependency | Required for RemoteA2aAgent HTTP calls |
| `LiteLlm` wrapper | Use for non-Gemini models (OpenRouter, etc.) |

## Reference

See full implementation: https://github.com/jaigurum/course-creator
