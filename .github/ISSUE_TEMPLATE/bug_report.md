---
name: Bug report
about: Something is broken — scenario errors, wrong scores, provider failures
title: "[BUG] "
labels: bug
assignees: ''
---

## What happened

<!-- A clear description of the bug. -->

## Steps to reproduce

```bash
# Exact commands that reproduce the issue
.venv/bin/python run.py --model ... --scenario ... --runs 1 --verbose
```

## Expected behavior

<!-- What should have happened. -->

## Actual behavior

<!-- What actually happened. Paste error output here. -->

## Raw result (if applicable)

<!-- Paste the relevant lines from results/run_<SCENARIO>_<MODEL>.jsonl -->

```json

```

## Environment

| Field | Value |
|-------|-------|
| ABS version / commit | |
| Python version | |
| uv version | |
| Ollama version (`ollama --version`) | |
| Model (`ollama list`) | |
| OS | |
| GPU / VRAM | |

## GPU state at time of run

<!-- Output of: nvidia-smi --query-gpu=name,memory.used,memory.free --format=csv -->

```
```

## Additional context

<!-- Anything else relevant — other models loaded, agent frameworks running, etc. -->
