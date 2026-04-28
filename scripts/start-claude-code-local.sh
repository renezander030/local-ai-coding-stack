#!/usr/bin/env bash
# Start Ollama with sane Claude Code defaults and launch the agent.
#
# Defaults: 32K context, Gemma 4 26B-A4B as Opus/Sonnet, gpt-oss:20b as Haiku.
# Override any value via env: OLLAMA_CONTEXT_LENGTH, ANTHROPIC_DEFAULT_OPUS_MODEL, etc.

set -euo pipefail

export OLLAMA_CONTEXT_LENGTH="${OLLAMA_CONTEXT_LENGTH:-32768}"
export ANTHROPIC_BASE_URL="${ANTHROPIC_BASE_URL:-http://localhost:11434}"
export ANTHROPIC_AUTH_TOKEN="${ANTHROPIC_AUTH_TOKEN:-ollama}"
export ANTHROPIC_DEFAULT_OPUS_MODEL="${ANTHROPIC_DEFAULT_OPUS_MODEL:-gemma4:26b-a4b}"
export ANTHROPIC_DEFAULT_SONNET_MODEL="${ANTHROPIC_DEFAULT_SONNET_MODEL:-gemma4:26b-a4b}"
export ANTHROPIC_DEFAULT_HAIKU_MODEL="${ANTHROPIC_DEFAULT_HAIKU_MODEL:-gpt-oss:20b}"

echo "Starting Ollama with context=$OLLAMA_CONTEXT_LENGTH"
ollama serve &
OLLAMA_PID=$!

cleanup() {
  kill "$OLLAMA_PID" 2>/dev/null || true
}
trap cleanup EXIT INT TERM

# Wait for Ollama to be ready
echo "Waiting for Ollama at $ANTHROPIC_BASE_URL ..."
for _ in $(seq 1 60); do
  if curl -sf "$ANTHROPIC_BASE_URL/api/version" > /dev/null; then
    break
  fi
  sleep 0.5
done

echo "Launching Claude Code -> $ANTHROPIC_BASE_URL"
echo "Opus/Sonnet model: $ANTHROPIC_DEFAULT_OPUS_MODEL"
echo "Haiku model:       $ANTHROPIC_DEFAULT_HAIKU_MODEL"

claude
