#!/bin/bash
# This script configures Firebase Storage CORS settings to allow uploads
# from the Firebase Studio development environment.

# Step 1: Get the Project ID from gcloud config (more reliable method)
PROJECT_ID=$(gcloud config get-value project)
if [ -z "$PROJECT_ID" ]; then
  echo "Error: Could not determine Firebase Project ID using 'gcloud config get-value project'."
  echo "Please ensure you are authenticated with gcloud and have a project configured."
  exit 1
fi
echo "Firebase Project ID: $PROJECT_ID"

# Step 2: Enable the Firebase Storage API for the project.
# This is an idempotent operation and ensures the default bucket is created/available.
echo "Enabling Firebase Storage API (firebasestorage.googleapis.com)..."
gcloud services enable firebasestorage.googleapis.com --project=$PROJECT_ID
echo "API enabled."

# Step 3: Wait for a few seconds to allow the bucket to be provisioned.
echo "Waiting 10 seconds for bucket provisioning..."
sleep 10

# Step 4: Create the CORS configuration file
cat > cors-config.json << EOL
[
  {
    "origin": [
      "http://localhost:3000",
      "http://127.0.0.1:3000",
      "https://6000--firebase-studio-1756796276779.cluster-3gc7bglotjgwuxlqpiut7yyqt4.cloudworkstations.dev",
      "https://studio--vendorverse-rhu2g.us-central1.hosted.app",
      "https://vendorverse-rhu2g.web.app"
    ],
    "method": [
      "GET",
      "POST",
      "PUT",
      "DELETE",
      "OPTIONS"
    ],
    "responseHeader": [
      "Content-Type",
      "Authorization",
      "x-goog-resumable"
    ],
    "maxAgeSeconds": 3600
  }
]
EOL

# Step 5: Apply the CORS configuration to the default storage bucket
# Use the correct bucket name format for new Firebase projects
BUCKET_NAME="gs://${PROJECT_ID}.firebasestorage.app"
echo "Applying CORS configuration to bucket: $BUCKET_NAME"
gcloud storage buckets update $BUCKET_NAME --cors-file=./cors-config.json

# Step 6: Clean up the configuration file
rm cors-config.json

echo "CORS configuration applied successfully."
