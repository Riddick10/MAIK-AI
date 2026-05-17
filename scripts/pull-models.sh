#!/bin/bash
# Sprach- und Embedding-Modelle herunterladen
set -e

MODELS=(
  "qwen2.5:14b"
  "nomic-embed-text"
)

for MODEL in "${MODELS[@]}"; do
  if ollama list | grep -q "^$MODEL"; then
    echo ">>> $MODEL bereits vorhanden"
  else
    echo ">>> $MODEL herunterladen..."
    ollama pull "$MODEL"
  fi
done

echo ""
echo "Verfuegbare Modelle:"
ollama list
