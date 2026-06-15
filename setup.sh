#!/usr/bin/env bash
set -euo pipefail

# Agent Benchmark Suite — First-time setup
# Usage: ./setup.sh

echo "=== Agent Benchmark Suite Setup ==="
echo ""

# Check prerequisites
if ! command -v python3 >/dev/null 2>&1; then
    echo "Error: python3 is required (3.11+)."
    echo "Install it from https://www.python.org/downloads/ or via your package manager."
    exit 1
fi

PYTHON_VERSION=$(python3 -c 'import sys; print(f"{sys.version_info.major}.{sys.version_info.minor}")')
PYTHON_MAJOR=$(echo "$PYTHON_VERSION" | cut -d. -f1)
PYTHON_MINOR=$(echo "$PYTHON_VERSION" | cut -d. -f2)

if [ "$PYTHON_MAJOR" -lt 3 ] || { [ "$PYTHON_MAJOR" -eq 3 ] && [ "$PYTHON_MINOR" -lt 11 ]; }; then
    echo "Error: Python 3.11+ is required. Found: $PYTHON_VERSION"
    exit 1
fi

echo "Python $PYTHON_VERSION found."

if ! command -v uv >/dev/null 2>&1; then
    echo ""
    echo "uv not found. Installing uv..."
    curl -LsSf https://astral.sh/uv/install.sh | sh
    # Add uv to PATH for the rest of this script
    export PATH="$HOME/.cargo/bin:$HOME/.local/bin:$PATH"
    if ! command -v uv >/dev/null 2>&1; then
        echo "Error: uv installation failed. Install manually: https://github.com/astral-sh/uv"
        exit 1
    fi
fi

echo "uv $(uv --version) found."

# Check Ollama (warn but don't block — user may be running it on another host)
if ! command -v ollama >/dev/null 2>&1; then
    echo ""
    echo "Warning: ollama not found in PATH."
    echo "ABS requires Ollama running at localhost:11434 to execute benchmarks."
    echo "Install from https://ollama.com"
    echo ""
fi

# Environment
if [ ! -f .env ]; then
    cp .env.example .env
    echo "Created .env from .env.example — edit it if Ollama is not at localhost:11434."
fi

# Virtual environment
if [ ! -d .venv ]; then
    echo ""
    echo "Creating virtual environment..."
    uv venv .venv
fi

# Dependencies
echo ""
echo "Installing dependencies..."
uv pip install -e ".[dev]"

echo ""
echo "=== Setup complete ==="
echo ""
echo "Next steps:"
echo ""
echo "  1. Make sure Ollama is running:      ollama serve"
echo "  2. Pull a model to benchmark:        ollama pull qwen3.5:9b"
echo "  3. Run the benchmark:                .venv/bin/python run.py --model qwen3.5:9b"
echo "  4. View results:                     .venv/bin/python run.py --report"
echo "  5. Compare two models:               .venv/bin/python compare.py --models qwen3.5:9b granite4.1:8b"
echo ""
echo "  Using Claude Code? CLAUDE.md has full context on architecture and commands."
echo ""
