#!/usr/bin/env bash

set -euo pipefail

imageName="hello-devops"
containerName="hello"
hostPort="8080"

echo "Building image..."
docker build -t "$imageName" .

echo "Stopping any old container..."
docker rm -f "$containerName" 2>/dev/null || true

echo "Starting container..."
docker run -d -p "$hostPort:80" --name "$containerName" "$imageName"

echo "Waiting for the app to start..."
sleep 2

echo "Checking the page..."
# -f makes curl fail on HTTP errors, -s hides progress output
if curl -fs "http://localhost:$hostPort" | grep -q "Hello, World!"; then
  echo "OK: page is up at http://localhost:$hostPort"
else
  echo "FAILED: page did not respond as expected"
  docker logs "$containerName"
  exit 1
fi
