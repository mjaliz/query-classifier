#!/bin/bash
set -e

echo "Stopping Fashion Classifier service..."
docker compose down
echo "Service stopped."
