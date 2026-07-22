#!/bin/bash
set -e

MODEL_NAME=${1:-"hf.co/RavichandranJ/Dolphin3-Cyber-8B-GGUF:Q2_K"}

echo "Installing Ollama..."
curl -fsSL https://ollama.com/install.sh | sh

echo "Starting Ollama server in background..."
# We run it in the background and log output to the logs directory.
# Note: OLLAMA_MODELS is exported from GitHub Actions env.
export OLLAMA_HOST=0.0.0.0:11434
ollama serve > "$LOG_DIR/ollama_server.log" 2>&1 &

echo "Waiting for Ollama to start..."
until curl -s http://localhost:11434/api/tags > /dev/null; do
  sleep 2
done
echo "Ollama API is responding."

echo "Pulling model: $MODEL_NAME"
ollama pull $MODEL_NAME

echo "Verifying model is available..."
ollama list

echo "Testing inference with model: $MODEL_NAME"
curl -s -X POST http://localhost:11434/api/generate -d '{
  "model": "'"$MODEL_NAME"'",
  "prompt": "Hello! Can you confirm you are working?",
  "stream": false
}' | jq '.response'

echo "Ollama setup and test completed successfully."
