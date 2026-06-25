#!/usr/bin/env bash
# Downloads Ollama models. Run while online.
# (If you plan to go offline later, run this before disconnecting.)
# Usage: ./08_pull_models.sh [default]
#
# Verify tags at https://ollama.com/library — adjust the list below for your
# hardware and for whatever Qwen release is current.

set -uo pipefail

PROFILE="${1:-default}"

echo "=== Pulling Ollama Models (Profile: $PROFILE) ==="

# Check Ollama is running
if ! curl -s http://localhost:11434/api/tags &>/dev/null; then
    echo "Ollama is not running. Start it first:"
    echo "  ollama serve   (or: sudo systemctl start ollama)"
    exit 1
fi

case "$PROFILE" in
    default)
        # Reference box: 32 GB RAM, RTX 4070 8 GB VRAM. Qwen only. ~34 GB disk.
        models=(
            "qwen3.5:4b"          # Fast reasoning (3.4 GB)
            "qwen3.5:9b"          # Fast coding (6.6 GB, fits GPU)
            "qwen3.5:35b"         # Best coding + reasoning (24 GB)
            "nomic-embed-text"    # Embeddings (274 MB)
        )
        ;;
    *)
        echo "Unknown profile: $PROFILE"
        echo "Usage: $0 [default]"
        exit 1
        ;;
esac

echo ""
echo "Models to download:"
for model in "${models[@]}"; do
    echo "  - $model"
done
echo ""

failed=()
for model in "${models[@]}"; do
    echo "Pulling $model..."
    if ollama pull "$model"; then
        echo "  Done."
    else
        echo "  FAILED: $model (check the tag at https://ollama.com/library)"
        failed+=("$model")
    fi
    echo ""
done

echo "=== Installed Models ==="
ollama list

if [[ ${#failed[@]} -gt 0 ]]; then
    echo ""
    echo "Could not pull: ${failed[*]}"
    echo "Fix the tags in this script and re-run."
    exit 1
fi
