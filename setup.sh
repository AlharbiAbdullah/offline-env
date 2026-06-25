#!/usr/bin/env bash
# One-shot setup for a fresh Ubuntu box (run while online).
# Installs dev tools, the local-AI stack, and Docker, then verifies.
#
# Usage:
#   ./setup.sh                 # install everything (no model download)
#   ./setup.sh --with-models   # also pull the Ollama models (~34 GB)
#   ./setup.sh --help
#
# Re-running is safe: each step skips work that is already done.

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCRIPTS="$ROOT_DIR/scripts"

WITH_MODELS=0
for arg in "$@"; do
    case "$arg" in
        --with-models) WITH_MODELS=1 ;;
        -h|--help)
            sed -n '2,10p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
            exit 0
            ;;
        *) echo "Unknown option: $arg (try --help)"; exit 1 ;;
    esac
done

# Sanity: this runner targets Ubuntu/apt.
if ! command -v apt-get &>/dev/null; then
    echo "This setup targets Ubuntu (apt-get not found). Aborting."
    exit 1
fi
if [[ -r /etc/os-release ]] && ! grep -qi 'ubuntu' /etc/os-release; then
    echo "WARNING: this does not look like Ubuntu. Scripts assume apt + Ubuntu repos."
    echo "Press Ctrl-C to abort, or Enter to continue anyway."
    read -r _
fi

# Warm the sudo cache so the run doesn't stall mid-way asking for a password.
# Best-effort: works on an interactive terminal, and is skipped cleanly when
# there is no TTY (unattended runs) so 'set -e' can't abort us here.
echo "Requesting sudo (needed for apt installs)..."
sudo -v 2>/dev/null || echo "  (sudo not pre-cached — you may be prompted during install)"

step() {
    local title="$1"; local script="$2"
    echo ""
    echo "=================================================="
    echo "  $title"
    echo "=================================================="
    bash "$SCRIPTS/$script"
}

step "1/6  Dev tools (Python, Node, uv, git, ripgrep...)" "07_install_devtools.sh"
step "2/6  Ollama (local LLM runtime)"                    "01_install_ollama.sh"
step "3/6  Docker Engine"                                 "05_install_docker.sh"
step "4/6  VS Code + Continue.dev"                        "02_install_vscode.sh"
step "5/6  OpenCode (CLI agent)"                          "03_install_opencode.sh"
step "6/6  Aider (CLI agent)"                             "04_install_aider.sh"

if [[ "$WITH_MODELS" -eq 1 ]]; then
    echo ""
    echo "=================================================="
    echo "  Pulling Ollama models (~34 GB)"
    echo "=================================================="
    bash "$SCRIPTS/08_pull_models.sh"
fi

echo ""
echo "=================================================="
echo "  Verifying"
echo "=================================================="
bash "$SCRIPTS/09_verify_setup.sh" || true

echo ""
echo "=================================================="
echo "  Done."
echo "=================================================="
echo "Next steps:"
echo "  1. Open a NEW shell (or 'source ~/.bashrc') so ~/.local/bin is on PATH"
echo "     and your docker group membership takes effect."
if [[ "$WITH_MODELS" -ne 1 ]]; then
    echo "  2. Download the models:   ./scripts/08_pull_models.sh"
fi
echo "  3. Re-verify any time:    ./scripts/09_verify_setup.sh"
