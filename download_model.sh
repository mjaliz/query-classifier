#!/bin/bash
set -e

MODEL_DIR="./model"

if [ -d "$MODEL_DIR" ] && [ -f "$MODEL_DIR/config.json" ]; then
    echo "Model already downloaded in $MODEL_DIR"
    exit 0
fi

echo "Downloading model from HuggingFace..."
mkdir -p "$MODEL_DIR"

python3 -c "
from transformers import AutoModelForSequenceClassification, AutoTokenizer
print('Downloading mjaliz/fashion-classifier...')
model = AutoModelForSequenceClassification.from_pretrained('mjaliz/fashion-classifier')
tokenizer = AutoTokenizer.from_pretrained('mjaliz/fashion-classifier')
model.save_pretrained('./model')
tokenizer.save_pretrained('./model')
print('Model saved to ./model')
"

echo "Model download complete!"
