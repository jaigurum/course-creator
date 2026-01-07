# 🎓 Course Creator - Multi-Agent AI System

<div align="center">

[![Python](https://img.shields.io/badge/Python-3.10+-blue.svg)](https://python.org)
[![Google ADK](https://img.shields.io/badge/Google%20ADK-1.16+-green.svg)](https://github.com/google/adk)
[![A2A Protocol](https://img.shields.io/badge/A2A-Protocol-orange.svg)](https://github.com/google/A2A)
[![Cloud Run](https://img.shields.io/badge/Cloud%20Run-Ready-4285F4.svg)](https://cloud.google.com/run)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

**A production-ready multi-agent AI system demonstrating advanced agent orchestration, distributed microservices architecture, and real-time agent-to-agent communication.**

[Demo Video](https://www.youtube.com/watch?v=j_l-9uNX2SA) • [Live App](https://orchestrator-135041260880.us-central1.run.app) • [Documentation](#how-it-works)

</div>

---

## 🌟 Key Features

- **🤖 Multi-Agent Orchestration** - Four specialized AI agents working together
- **🔄 A2A Protocol** - Google's Agent-to-Agent protocol for inter-service communication
- **🔁 Self-Improving Loop** - Iterative research refinement with quality feedback
- **☁️ Cloud-Native** - Deployed on Google Cloud Run with auto-scaling
- **🎨 Real-Time UI** - Live agent activity sidebar showing agent conversations
- **🔌 Hybrid AI Models** - Uses both Gemini and OpenRouter models via LiteLLM

## 🏗️ Architecture

This project showcases a **distributed microservices architecture** where each agent runs as an independent container, communicating via the A2A protocol:

```
                                    ┌─────────────────────────────────────┐
                                    │           USER BROWSER              │
                                    └─────────────────┬───────────────────┘
                                                      │
                                    ┌─────────────────▼───────────────────┐
                                    │         🎭 ORCHESTRATOR             │
                                    │      (FastAPI + Web Frontend)       │
                                    │                                     │
                                    │   ┌─────────────────────────────┐   │
                                    │   │     Course Pipeline         │   │
                                    │   │  ┌─────────────────────┐    │   │
                                    │   │  │   Research Loop     │    │   │
                                    │   │  │   (max 3 retries)   │    │   │
                                    │   │  └─────────────────────┘    │   │
                                    │   │            │                │   │
                                    │   │  ┌─────────▼─────────┐      │   │
                                    │   │  │  Content Builder  │      │   │
                                    │   │  └───────────────────┘      │   │
                                    │   └─────────────────────────────┘   │
                                    └───────┬───────────┬───────────┬─────┘
                                            │           │           │
                         ┌──────────────────┼───────────┼───────────┼──────────────────┐
                         │                  │           │           │                  │
              ┌──────────▼──────────┐ ┌─────▼─────┐ ┌───▼────────────▼───┐              │
              │    🔍 RESEARCHER    │ │  ⚖️ JUDGE  │ │  ✍️ CONTENT BUILDER │              │
              │                     │ │           │ │                     │              │
              │  • Google Search    │ │  • Quality│ │  • Course Outline   │              │
              │  • Live Web Data    │ │    Check  │ │  • Lesson Plans     │              │
              │  • Fact Gathering   │ │  • Pass/  │ │  • Exercises        │              │
              │                     │ │    Fail   │ │                     │              │
              │  [Gemini 2.5 Flash] │ │ [MiMo-V2] │ │     [MiMo-V2]       │              │
              └─────────────────────┘ └───────────┘ └─────────────────────┘              │
                         │                                                              │
                         └───────────────── A2A Protocol ───────────────────────────────┘
```

### Agent Responsibilities

| Agent | Port | Model | Responsibility |
|-------|------|-------|----------------|
| **Orchestrator** | 8000 | - | Pipeline coordination, Web UI, SSE streaming |
| **Researcher** | 8001 | Gemini 2.5 Flash | Web search, information gathering |
| **Judge** | 8002 | MiMo-V2 (OpenRouter) | Quality evaluation, pass/fail decisions |
| **Content Builder** | 8003 | MiMo-V2 (OpenRouter) | Course structure, lesson content |

## 🛠️ Technologies Used

<table>
<tr>
<td>

### Core Stack
- **Google ADK** - Agent Development Kit
- **A2A Protocol** - Agent-to-Agent communication
- **LiteLLM** - Multi-provider LLM support
- **FastAPI** - Modern async web framework
- **Pydantic** - Data validation

</td>
<td>

### AI Models
- **Gemini 2.5 Flash** - Google's latest model
- **Xiaomi MiMo-V2** - Via OpenRouter
- **Google Search** - Live web integration

</td>
<td>

### Infrastructure
- **Docker** - Containerization
- **Google Cloud Run** - Serverless deployment
- **Cloud Build** - CI/CD pipeline
- **uv** - Fast Python package manager

</td>
</tr>
</table>

## 🚀 Quick Start

### Prerequisites

- Python 3.10+
- [uv](https://github.com/astral-sh/uv) package manager
- Google API Key (for Gemini)
- OpenRouter API Key (for MiMo-V2)

### Local Development

```bash
# Clone the repository
git clone https://github.com/jaigurum/course-creator.git
cd course-creator

# Create run_locally.bat (Windows) with your API keys:
# set GOOGLE_API_KEY=your-key
# set OPENROUTER_API_KEY=your-key

# Run all services
./run_locally.bat   # Windows
./run_locally.sh    # Linux/Mac

# Open http://localhost:8000
```

### Cloud Deployment

```bash
# Set environment variables
export GOOGLE_API_KEY="your-key"
export OPENROUTER_API_KEY="your-key"

# Deploy to Cloud Run
./deploy.sh YOUR_PROJECT_ID us-central1
```

## 📂 Project Structure

```
course_creator/
├── orchestrator/           # 🎭 Main service (Port 8000)
│   ├── app/
│   │   ├── agent.py       # Pipeline: LoopAgent + SequentialAgent + RemoteA2aAgent
│   │   └── server.py      # FastAPI + SSE streaming
│   └── frontend/          # Real-time web UI with agent activity sidebar
│
├── researcher/             # 🔍 Research agent (Port 8001)
│   └── app/
│       └── agent.py       # Google Search integration, gemini-2.5-flash
│
├── judge/                  # ⚖️ Quality control (Port 8002)
│   └── app/
│       └── agent.py       # Pass/Fail evaluation via LiteLLM + OpenRouter
│
├── content_builder/        # ✍️ Content generation (Port 8003)
│   └── app/
│       └── agent.py       # Course structure via LiteLLM + OpenRouter
│
├── cloudbuild.yaml        # Google Cloud Build config
├── deploy.sh              # One-click Cloud Run deployment
└── DEPLOY.md              # Deployment documentation
```

## 🔄 How It Works

```mermaid
sequenceDiagram
    participant U as User
    participant O as Orchestrator
    participant R as Researcher
    participant J as Judge
    participant C as Content Builder

    U->>O: Enter topic "Machine Learning"
    
    loop Max 3 iterations
        O->>R: Research topic
        R-->>O: Research findings
        O->>J: Evaluate research quality
        J-->>O: {"status": "pass/fail", "feedback": "..."}
        alt status == "fail"
            Note over O,J: Loop continues with feedback
        else status == "pass"
            Note over O,J: Exit loop
        end
    end
    
    O->>C: Create course from findings
    C-->>O: Structured course content
    O-->>U: Display course with ToC
```

## 🎨 UI Features

- **Real-time Agent Activity Panel** - Watch agents communicate in real-time
- **SSE Streaming** - Progress updates as agents work
- **Glassmorphic Design** - Modern dark theme UI
- **Course Display** - Formatted output with table of contents

## 📊 Skills Demonstrated

✅ **Multi-Agent AI Systems** - Designing and orchestrating multiple specialized AI agents  
✅ **Distributed Architecture** - Microservices with independent scaling  
✅ **Google ADK Expertise** - LoopAgent, SequentialAgent, RemoteA2aAgent  
✅ **A2A Protocol** - Agent-to-Agent communication patterns  
✅ **LiteLLM Integration** - Multi-provider LLM support (Gemini + OpenRouter)  
✅ **Cloud-Native Development** - Docker, Cloud Run, Cloud Build  
✅ **Real-time Web Apps** - SSE streaming, async Python  
✅ **Production Deployment** - End-to-end from local dev to cloud  

## 📄 License

MIT License - feel free to use this project as a reference for your own multi-agent systems!

## 🔗 Resources

- [Google ADK Documentation](https://github.com/google/adk)
- [A2A Protocol Spec](https://github.com/google/A2A)
- [LiteLLM Documentation](https://docs.litellm.ai/)
- [Video Demo](https://www.youtube.com/watch?v=j_l-9uNX2SA)

---

<div align="center">
Built with ❤️ using Google ADK and A2A Protocol
</div>
