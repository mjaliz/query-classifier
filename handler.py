import json
import logging
import os
from abc import ABC

import torch
from transformers import AutoModelForSequenceClassification, AutoTokenizer
from ts.torch_handler.base_handler import BaseHandler

logger = logging.getLogger(__name__)


class FashionClassifierHandler(BaseHandler, ABC):
    def __init__(self):
        super().__init__()
        self.initialized = False
        self.model = None
        self.tokenizer = None
        self.device = None
        self.id2label = None

    def initialize(self, ctx):
        self.manifest = ctx.manifest
        properties = ctx.system_properties
        model_dir = properties.get("model_dir")
        
        self.device = torch.device(
            "cuda:" + str(properties.get("gpu_id"))
            if torch.cuda.is_available() and properties.get("gpu_id") is not None
            else "cpu"
        )
        logger.info(f"Using device: {self.device}")

        self.tokenizer = AutoTokenizer.from_pretrained(model_dir)
        self.model = AutoModelForSequenceClassification.from_pretrained(model_dir)
        self.model.to(self.device)
        self.model.eval()

        config_path = os.path.join(model_dir, "config.json")
        if os.path.exists(config_path):
            with open(config_path, "r") as f:
                config = json.load(f)
                self.id2label = config.get("id2label", {})

        self.initialized = True
        logger.info("Model initialized successfully")

    def preprocess(self, requests):
        texts = []
        for idx, data in enumerate(requests):
            input_text = data.get("data") or data.get("body")
            if isinstance(input_text, (bytes, bytearray)):
                input_text = input_text.decode("utf-8")
            if isinstance(input_text, dict):
                input_text = input_text.get("text", input_text.get("input", ""))
            texts.append(input_text)

        inputs = self.tokenizer(
            texts,
            padding=True,
            truncation=True,
            max_length=512,
            return_tensors="pt"
        )
        return {k: v.to(self.device) for k, v in inputs.items()}

    def inference(self, inputs):
        with torch.no_grad():
            outputs = self.model(**inputs)
            probabilities = torch.nn.functional.softmax(outputs.logits, dim=-1)
        return probabilities

    def postprocess(self, inference_output):
        results = []
        probabilities = inference_output.cpu().numpy()
        
        for prob in probabilities:
            predicted_idx = prob.argmax()
            label = self.id2label.get(str(predicted_idx), str(predicted_idx)) if self.id2label else str(predicted_idx)
            confidence = float(prob[predicted_idx])
            
            all_scores = {
                self.id2label.get(str(i), str(i)) if self.id2label else str(i): float(p)
                for i, p in enumerate(prob)
            }
            
            results.append({
                "label": label,
                "confidence": confidence,
                "scores": all_scores
            })
        return results
