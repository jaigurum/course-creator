FROM python:3.11-slim

WORKDIR /app

# Install uv
RUN pip install uv

# Copy project files
COPY pyproject.toml .
COPY app/ app/
COPY frontend/ frontend/

# Install dependencies
RUN uv sync

# Cloud Run uses PORT env var
ENV PORT=8080
EXPOSE 8080

# Run the server
CMD ["sh", "-c", "uv run uvicorn app.server:app --host 0.0.0.0 --port $PORT"]
