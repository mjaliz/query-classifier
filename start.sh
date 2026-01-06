#!/bin/bash
set -e

echo "=== Fashion Classifier Service ==="

# Check and download model if needed
if [ ! -d "./model" ] || [ ! -f "./model/config.json" ]; then
    echo "Model not found. Downloading..."
    ./download_model.sh
fi

echo "Building and starting service..."

if command -v nvidia-smi &> /dev/null; then
    echo "GPU detected, using GPU dockerfile"
    docker compose up -d fashion-classifier
else
    echo "No GPU detected, using CPU dockerfile"
    docker compose --profile cpu up -d fashion-classifier-cpu
fi

echo "Waiting for service to be ready..."
sleep 10

for i in {1..30}; do
    if curl -s http://localhost:8080/ping > /dev/null 2>&1; then
        echo "Service is ready!"
        echo ""
        echo "Endpoints:"
        echo "  Inference: http://localhost:8080/predictions/fashion-classifier"
        echo "  Health:    http://localhost:8080/ping"
        echo "  Metrics:   http://localhost:8082/metrics"
        echo ""
        echo "Test with:"
        echo '  curl -X POST http://localhost:8080/predictions/fashion-classifier -H "Content-Type: application/json" -d "{\"text\": \"red summer dress\"}"'
        exit 0
    fi
    echo "Waiting for service... ($i/30)"
    sleep 10
done

echo "Service failed to start. Check logs with: docker compose logs"
exit 1
