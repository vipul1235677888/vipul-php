#!/usr/bin/env bash
set -euo pipefail

APP_NAME="my-app"
IMAGE_NAME="my-app:latest"
HOST_PORT=80
CONTAINER_PORT=3000
BRANCH="main"

echo ">>> Pulling latest code from $BRANCH..."
git pull origin "$BRANCH"

echo ">>> Building Docker image..."
docker build -t "$IMAGE_NAME" .

echo ">>> Stopping and removing old container (if running)..."
if docker ps -a --format '{{.Names}}' | grep -Eq "^${APP_NAME}\$"; then
  docker stop "$APP_NAME"
  docker rm "$APP_NAME"
fi

echo ">>> Starting new container..."
docker run -d \
  --name "$APP_NAME" \
  --restart unless-stopped \
  -p "${HOST_PORT}:${CONTAINER_PORT}" \
  "$IMAGE_NAME"

echo ">>> Cleaning up dangling images..."
docker image prune -f

echo ">>> Deployment successful!"
