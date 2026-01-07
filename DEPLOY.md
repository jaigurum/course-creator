# Deploy to Google Cloud Run

## Prerequisites

1. **Google Cloud CLI** installed: https://cloud.google.com/sdk/docs/install
2. **Authenticated**: Run `gcloud auth login`
3. **Project with billing enabled**

## Quick Deploy

### 1. Set Environment Variables

```bash
export GOOGLE_API_KEY="your-gemini-api-key"
export OPENROUTER_API_KEY="your-openrouter-api-key"
```

### 2. Run Deployment Script

```bash
# On Linux/Mac
chmod +x deploy.sh
./deploy.sh YOUR_PROJECT_ID us-central1

# On Windows (Git Bash)
bash deploy.sh YOUR_PROJECT_ID us-central1
```

### 3. Access Your App

The script will output the Orchestrator URL. Open it in your browser!

## Manual Deployment

If you prefer to deploy manually:

```bash
# Set project
gcloud config set project YOUR_PROJECT_ID

# Build images
gcloud builds submit --config=cloudbuild.yaml --substitutions=COMMIT_SHA=latest

# Deploy each service (see deploy.sh for full commands)
```

## Costs

- **Cloud Run**: Pay per request (generous free tier)
- **Cloud Build**: 120 build-minutes/day free
- **Artifact Registry**: 0.5 GB free storage

## Cleanup

```bash
gcloud run services delete orchestrator researcher judge content-builder --region=us-central1
```
