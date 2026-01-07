#!/bin/bash
# Deploy Course Creator to Google Cloud Run
# Usage: ./deploy.sh <PROJECT_ID> <REGION>
# Example: ./deploy.sh my-project-123 us-central1

set -e

PROJECT_ID=${1:-$(gcloud config get-value project)}
REGION=${2:-us-central1}

if [ -z "$PROJECT_ID" ]; then
    echo "Error: PROJECT_ID is required"
    echo "Usage: ./deploy.sh <PROJECT_ID> <REGION>"
    exit 1
fi

echo "=========================================="
echo "Deploying Course Creator to Cloud Run"
echo "Project: $PROJECT_ID"
echo "Region: $REGION"
echo "=========================================="

# Enable required APIs
echo "Enabling required APIs..."
gcloud services enable run.googleapis.com --project=$PROJECT_ID
gcloud services enable cloudbuild.googleapis.com --project=$PROJECT_ID
gcloud services enable artifactregistry.googleapis.com --project=$PROJECT_ID

# Build and push images using Cloud Build
echo "Building Docker images..."
gcloud builds submit --config=cloudbuild.yaml --project=$PROJECT_ID --substitutions=COMMIT_SHA=latest

# Deploy Researcher Agent
echo "Deploying Researcher Agent..."
gcloud run deploy researcher \
    --image gcr.io/$PROJECT_ID/researcher:latest \
    --platform managed \
    --region $REGION \
    --allow-unauthenticated \
    --set-env-vars "GOOGLE_API_KEY=${GOOGLE_API_KEY}" \
    --memory 1Gi \
    --timeout 300 \
    --project=$PROJECT_ID

RESEARCHER_URL=$(gcloud run services describe researcher --region=$REGION --project=$PROJECT_ID --format='value(status.url)')
echo "Researcher deployed at: $RESEARCHER_URL"

# Deploy Judge Agent
echo "Deploying Judge Agent..."
gcloud run deploy judge \
    --image gcr.io/$PROJECT_ID/judge:latest \
    --platform managed \
    --region $REGION \
    --allow-unauthenticated \
    --set-env-vars "OPENROUTER_API_KEY=${OPENROUTER_API_KEY}" \
    --memory 512Mi \
    --timeout 300 \
    --project=$PROJECT_ID

JUDGE_URL=$(gcloud run services describe judge --region=$REGION --project=$PROJECT_ID --format='value(status.url)')
echo "Judge deployed at: $JUDGE_URL"

# Deploy Content Builder Agent
echo "Deploying Content Builder Agent..."
gcloud run deploy content-builder \
    --image gcr.io/$PROJECT_ID/content-builder:latest \
    --platform managed \
    --region $REGION \
    --allow-unauthenticated \
    --set-env-vars "OPENROUTER_API_KEY=${OPENROUTER_API_KEY}" \
    --memory 512Mi \
    --timeout 300 \
    --project=$PROJECT_ID

CONTENT_BUILDER_URL=$(gcloud run services describe content-builder --region=$REGION --project=$PROJECT_ID --format='value(status.url)')
echo "Content Builder deployed at: $CONTENT_BUILDER_URL"

# Deploy Orchestrator with agent URLs
echo "Deploying Orchestrator..."
gcloud run deploy orchestrator \
    --image gcr.io/$PROJECT_ID/orchestrator:latest \
    --platform managed \
    --region $REGION \
    --allow-unauthenticated \
    --set-env-vars "GOOGLE_API_KEY=${GOOGLE_API_KEY},OPENROUTER_API_KEY=${OPENROUTER_API_KEY},RESEARCHER_AGENT_CARD_URL=${RESEARCHER_URL}/.well-known/agent.json,JUDGE_AGENT_CARD_URL=${JUDGE_URL}/.well-known/agent.json,CONTENT_BUILDER_AGENT_CARD_URL=${CONTENT_BUILDER_URL}/.well-known/agent.json" \
    --memory 1Gi \
    --timeout 600 \
    --project=$PROJECT_ID

ORCHESTRATOR_URL=$(gcloud run services describe orchestrator --region=$REGION --project=$PROJECT_ID --format='value(status.url)')

echo ""
echo "=========================================="
echo "Deployment Complete!"
echo "=========================================="
echo "Orchestrator URL: $ORCHESTRATOR_URL"
echo ""
echo "Open $ORCHESTRATOR_URL in your browser to use the app."
