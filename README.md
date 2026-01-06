# Fashion Classifier Service

Production-ready TorchServe deployment for the [mjaliz/fashion-classifier](https://huggingface.co/mjaliz/fashion-classifier) model.

## Quick Start

```bash
# Start service (auto-detects GPU/CPU)
./start.sh

# Stop service
./stop.sh
```

## Manual Docker Commands

```bash
# GPU
docker compose up -d fashion-classifier

# CPU only
docker compose --profile cpu up -d fashion-classifier-cpu
```

## API Usage

### Inference
```bash
curl -X POST http://localhost:8080/predictions/fashion-classifier \
  -H "Content-Type: application/json" \
  -d '{"text": "red summer dress"}'
```

### Health Check
```bash
curl http://localhost:8080/ping
```

### Metrics (Prometheus)
```bash
curl http://localhost:8082/metrics
```

## Configuration

Edit `config.properties` to tune performance:
- `default_workers_per_model`: Number of worker processes (default: 4)
- `batch_size`: Max batch size for inference (default: 32)
- `max_batch_delay`: Max wait time in ms for batching (default: 100)

## Ports
- 8080: Inference API
- 8081: Management API
- 8082: Metrics API
