#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
frontend_dir="${repo_root}/frontend"

echo "Building frontend locally..."
cd "${frontend_dir}"
npm ci
npm run build

echo "Building frontend image for Minikube..."
eval "$(minikube docker-env)"
docker build -f Dockerfile.runtime -t plateforme-frontend:latest .

echo "Restarting frontend deployment..."
kubectl rollout restart deployment frontend

echo "Done."
