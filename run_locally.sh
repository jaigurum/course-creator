#!/bin/bash

# Kill any existing processes on our ports
echo "Cleaning up existing processes..."
lsof -ti:8000,8001,8002,8003 | xargs kill -9 2>/dev/null || true

# Export environment variables
export GOOGLE_CLOUD_PROJECT="${GOOGLE_CLOUD_PROJECT:-your-project-id}"
export GOOGLE_CLOUD_LOCATION="${GOOGLE_CLOUD_LOCATION:-us-central1}"
# Use Gemini API locally (not Vertex AI)
export GOOGLE_GENAI_USE_VERTEXAI="False"

echo "Starting Course Creation AI Agent System..."
echo "============================================"

# Start Researcher Agent on port 8001
echo "Starting Researcher Agent on port 8001..."
APP_URL="http://localhost:8001" uv run uvicorn researcher.app.server:app --host 0.0.0.0 --port 8001 &
RESEARCHER_PID=$!

# Start Judge Agent on port 8002
echo "Starting Judge Agent on port 8002..."
APP_URL="http://localhost:8002" uv run uvicorn judge.app.server:app --host 0.0.0.0 --port 8002 &
JUDGE_PID=$!

# Start Content Builder Agent on port 8003
echo "Starting Content Builder Agent on port 8003..."
APP_URL="http://localhost:8003" uv run uvicorn content_builder.app.server:app --host 0.0.0.0 --port 8003 &
CONTENT_BUILDER_PID=$!

# Wait for agents to start
echo "Waiting for agents to initialize..."
sleep 5

# Start Orchestrator on port 8000
echo "Starting Orchestrator on port 8000..."
export RESEARCHER_AGENT_CARD_URL="http://localhost:8001/.well-known/agent.json"
export JUDGE_AGENT_CARD_URL="http://localhost:8002/.well-known/agent.json"
export CONTENT_BUILDER_AGENT_CARD_URL="http://localhost:8003/.well-known/agent.json"
export APP_URL="http://localhost:8000"

uv run uvicorn orchestrator.app.server:app --host 0.0.0.0 --port 8000 &
ORCHESTRATOR_PID=$!

echo ""
echo "============================================"
echo "All agents started successfully!"
echo ""
echo "Services:"
echo "  - Orchestrator (Main UI): http://localhost:8000"
echo "  - Researcher Agent:       http://localhost:8001"
echo "  - Judge Agent:            http://localhost:8002"
echo "  - Content Builder Agent:  http://localhost:8003"
echo ""
echo "Open http://localhost:8000 in your browser to start creating courses!"
echo ""
echo "Press Ctrl+C to stop all services"
echo "============================================"

# Trap SIGINT and SIGTERM to clean up background processes
cleanup() {
    echo ""
    echo "Shutting down all agents..."
    kill $RESEARCHER_PID $JUDGE_PID $CONTENT_BUILDER_PID $ORCHESTRATOR_PID 2>/dev/null
    exit 0
}

trap cleanup SIGINT SIGTERM

# Wait for all background processes
wait
