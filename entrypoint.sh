#!/bin/bash
set -e

MODEL_MOUNT="/home/model-server/model"
MAR_FILE="/home/model-server/model-store/fashion-classifier.mar"

# Check if model is mounted
if [ ! -d "$MODEL_MOUNT" ] || [ ! -f "$MODEL_MOUNT/config.json" ]; then
    echo "ERROR: Model not found at $MODEL_MOUNT"
    echo "Please run ./download_model.sh first and ensure the model directory is mounted."
    exit 1
fi

# Create .mar file if not exists
if [ ! -f "$MAR_FILE" ]; then
    echo "Creating model archive..."
    torch-model-archiver --model-name fashion-classifier \
        --version 1.0 \
        --handler /home/model-server/handler.py \
        --extra-files "$MODEL_MOUNT" \
        --export-path /home/model-server/model-store \
        --force
    echo "Model archive created."
fi

echo "Starting TorchServe..."
exec torchserve --start --model-store /home/model-server/model-store \
    --ts-config /home/model-server/config.properties --foreground
