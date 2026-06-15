# Agent Benchmark Suite (ABS)

**Version:** 0.1.0 | **Stack:** Python 3.11+, uv, Ollama | **Stage:** 1 of 4 (ABS → LOP → FORGE → REAL)

## What

ABS benchmarks local LLMs on real agent tasks — tool calling, multi-turn retention, tool chaining, long context — all running locally via Ollama. It is the first gate in a 4-stage certification funnel. 19 models tested; qwen3.5:9b is the current champion.

## Quick Start

```bash
./setup.sh                                    # First-time setup
.venv/bin/python run.py --model qwen3.5:9b   # Run all series against a model
.venv/bin/python run.py --report              # Summarize existing results
.venv/bin/python -m pytest tests/ -v         # Run unit tests
```

## Commands

```bash
# Install
uv venv .venv
uv pip install -e ".[dev]"

# Run
.venv/bin/python run.py --model qwen3.5:9b
.venv/bin/python run.py --model qwen3.5:9b --series T C
.venv/bin/python run.py --model qwen3.5:9b --scenario Q1 T3 C2
.venv/bin/python run.py --model qwen3.5:9b --think
.venv/bin/python run.py --model qwen3.5:9b --runs 5
.venv/bin/python run.py --provider aurelia --series F Q L
.venv/bin/python run.py --provider hermes  --series F Q L

# Compare
.venv/bin/python compare.py --models qwen3.5:9b gemma4:26b-a4b-it-q4_K_M

# Report
.venv/bin/python run.py --report

# Tests
.venv/bin/python -m pytest tests/ -v
```

## Architecture

```
abs/
├── config.py          # RunConfig, ProviderConfig dataclasses
├── scenario.py        # Scenario, Turn, ToolDef, ScoreSpec — the core data model
├── runner.py          # BenchmarkRunner — tool call loop, mock injection, JSONL write
├── scorer.py          # Scoring: keyword_match, json_schema, tool_call, latency (0–4)
├── reporter.py        # Rich table summary from result JSONL files
├── framework_runner.py # FrameworkRunner — delegates to real Aurelia/Hermes agents
└── providers/
    ├── base.py        # Provider protocol (abstract interface)
    ├── ollama.py      # Ollama via /api/chat (OpenAI-compatible)
    ├── aurelia_provider.py  # HTTP to Aurelia Chat API at :18790
    ├── hermes_provider.py   # subprocess hermes CLI
    └── llama_server.py      # llama.cpp server provider
scenarios/
├── tools.py           # ToolDef collections: AURELIA_TOOLS, HERMES_TOOLS, ALL_TOOLS
├── q_series.py        # Q1–Q4: quality without tools
├── t_series.py        # T1–T6: single tool selection + parameter accuracy
├── c_series.py        # C1–C5: tool chaining
├── l_series.py        # L1–L3: long context retention (7–10 turns)
├── m_series.py        # M1-A/H, M2-A/H: multi-agent profile comparison
└── f_series.py        # F1–F7: framework tasks with real tools
results/               # JSONL per scenario/model + BENCHMARK_RESULTS_*.md
reports/               # Analysis reports (Markdown)
```

Data flow: `run.py` CLI → `BenchmarkRunner` or `FrameworkRunner` → `Provider.chat()` → tool call loop with mock injection → `score_response()` → JSONL result written to `results/`.

For framework providers (Aurelia/Hermes), `FrameworkRunner` sends the scenario to the real agent; no mock injection — the agent executes real tools.

## Key Files

```
run.py                        # Main CLI — all flags documented in module docstring
compare.py                    # Two-model comparison table
abs/runner.py                 # Tool call loop (max 8 iterations, loop_exhausted flag)
abs/scorer.py                 # All scoring logic — extend here for new methods
abs/scenario.py               # Scenario dataclass — the definition of a test case
scenarios/tools.py            # Tool schemas for AURELIA_TOOLS / HERMES_TOOLS
scenarios/t_series.py         # Reference scenario file (simplest, well-annotated)
results/BENCHMARK_RESULTS_v0.4.md  # Latest published results
```

## Configuration

All configuration via environment variables. See `.env.example`:

| Variable | Required | Description |
|----------|----------|-------------|
| `OLLAMA_BASE_URL` | No | Ollama endpoint (default: `http://localhost:11434`) |
| `AURELIA_BASE_URL` | Only for `--provider aurelia` | Aurelia Chat API URL |
| `AURELIA_CONFIG` | Only for batch scripts | Path to `~/.aurelia/config/app.json` |
| `AURELIA_BIN` | Only for batch scripts | Path to Aurelia binary |
| `HERMES_CONFIG` | Only for batch scripts | Path to `~/.hermes/config.yaml` |

## Scoring Scale

All dimensions are 0–4. Scores are averaged across `--runs` (default: 3).

- **QUAL** — keyword coverage or JSON schema compliance
- **TOOL** — correct tool + correct parameters (0=no call, 1=wrong tool, 2-3=partial params, 4=exact)
- **LAT** — latency brackets: <3s=4, <8s=3, <20s=2, <60s=1, ≥60s=0

## Adding a New Scenario

1. Choose the right series file in `scenarios/`
2. Add a `Scenario(id=..., series=..., name=..., turns=[...], score_spec=ScoreSpec(...), ...)` entry
3. Add mock tool responses in `mock_tool_responses` if the scenario uses tools
4. Verify the scenario ID does not collide with existing ones
5. If it's a new series, add it to `scenarios/__init__.py` and `SERIES_MAP`

## Adding a New Provider

1. Create `abs/providers/<name>_provider.py` implementing the `Provider` protocol from `base.py`
2. Register it in `run.py` under `--provider` choices and in `_build_framework_runner()`

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).
