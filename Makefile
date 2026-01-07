.PHONY: install run-local playground test lint deploy setup-dev-env

# Install dependencies using uv
install:
	@echo "Installing uv if not present..."
	@which uv > /dev/null 2>&1 || pip install uv
	@echo "Installing dependencies..."
	uv sync --dev

# Run the distributed system locally without Docker
run-local:
	@echo "Starting all agents locally..."
	./run_locally.sh

# Launch ADK playground for the Orchestrator (requires make run-local in another terminal)
playground:
	@echo "Launching ADK playground..."
	@echo "NOTE: Make sure 'make run-local' is running in another terminal first!"
	RESEARCHER_AGENT_CARD_URL="http://localhost:8001/.well-known/agent.json" \
	JUDGE_AGENT_CARD_URL="http://localhost:8002/.well-known/agent.json" \
	CONTENT_BUILDER_AGENT_CARD_URL="http://localhost:8003/.well-known/agent.json" \
	uv run adk web --port 8080 orchestrator

# Run tests
test:
	@echo "Running unit tests..."
	uv run pytest tests/ -v
	@echo "Running integration tests..."
	uv run pytest tests/integration/ -v --ignore=tests/integration/skip/

# Lint code
lint:
	@echo "Running codespell..."
	uv run codespell --skip="venv,*.lock,frontend"
	@echo "Running ruff..."
	uv run ruff check .
	uv run ruff format --check .
	@echo "Running mypy..."
	uv run mypy .

# Deploy (placeholder - requires Cloud Run setup)
deploy:
	@echo "Deployment requires individual service deployment to Cloud Run."
	@echo "Each agent (researcher, judge, content_builder, orchestrator) must be deployed separately."
	@echo "After deployment, configure the Orchestrator with environment variables:"
	@echo "  - RESEARCHER_AGENT_CARD_URL"
	@echo "  - JUDGE_AGENT_CARD_URL"
	@echo "  - CONTENT_BUILDER_AGENT_CARD_URL"
	@echo "  - APP_URL"

# Setup development environment with Terraform
setup-dev-env:
	@echo "Setting up development environment..."
	cd deployment && terraform init && terraform apply -var="project_id=$(GOOGLE_CLOUD_PROJECT)"

# Clean up
clean:
	@echo "Cleaning up..."
	find . -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null || true
	find . -type d -name ".pytest_cache" -exec rm -rf {} + 2>/dev/null || true
	find . -type d -name ".mypy_cache" -exec rm -rf {} + 2>/dev/null || true
	find . -type d -name ".ruff_cache" -exec rm -rf {} + 2>/dev/null || true
	find . -type f -name "*.pyc" -delete 2>/dev/null || true
