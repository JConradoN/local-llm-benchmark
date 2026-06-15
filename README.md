# Agent Benchmark Suite (ABS)

**We benchmarked 19 local LLMs on real agent tasks. Here's what we found.**

Public benchmarks measure academic capabilities. ABS measures what on-premise agents actually do: call tools correctly, retain context across turns, chain operations, and remain consistent — all running 100% locally via Ollama.

> **Stage 1 of 4** in a progressive certification funnel: `ABS` → `LOP` → `FORGE` → `REAL`

---

## Key Findings

19 models entered. Here are the top results across the full suite (Q + T + C + L + M series, scale 0–4):

| Rank | Model | Overall | TOOL | tok/s | VRAM |
|------|-------|:-------:|:----:|------:|-----:|
| 1 | qwen3.5:9b | **3.60** | 4.00 | 44.7 | 6.6 GB |
| 2 | granite4.1:8b | 3.49 | 4.00 | 57.5 | 5.7 GB |
| 3 | gemma4:e4b (q8) | 3.46 | 4.00 | 51.3 | 11 GB |
| 4 | gemma4:26b | 3.42 | 4.00 | 68.2 | 17 GB |
| 5 | gemma4:e4b (q4) | 3.34 | 4.00 | 69.0 | 9.6 GB |
| 6 | qwen3.6:35b-a3b | 3.34 | 4.00 | 22.3 | 28 GB |
| 7 | granite4.1:30b | 3.31 | 4.00 | ~18 | 17 GB |

**What the data shows:**

- **Family predicts, scale delivers.** Within a good family (Qwen3.5, Gemma4), larger models score better. Across families, architectural quality dominates model size.
- **Tool selection accuracy saturates early.** Every model above 7B scores 4.0/4.0 on the T-series. The real discriminator is consistency across runs, not peak performance.
- **The biggest model does not win.** qwen3.6:35b-a3b (28 GB VRAM) scores the same as gemma4:e4b (9.6 GB). The score difference comes entirely from profile compatibility in the M-series.
- **Think mode helps on Q-series, hurts latency, is neutral on T-series.** Enabling `--think` improves reasoning scenarios by ~0.3 points but adds 30–60% latency.
- **Consistency (STAB) is the hidden discriminator.** A model that scores 3.5 on one run but varies ±1.5 across five runs is not production-viable.

Detailed reports (in Portuguese) are in `reports/`.

---

## The Certification Funnel

ABS is a gate, not a ranking. Models that fail here don't advance.

| Stage | Gate question | Filter |
|-------|--------------|--------|
| **ABS** (this repo) | Can it call tools at all? | 19 models entered |
| **LOP** | Does it hold under operational load? | — |
| **FORGE** | Can it function as an autonomous agent? | 7 advanced |
| **REAL** | Does it work in production? | 4 proven |

---

## Benchmark Series

| Series | Focus | Scenarios |
|--------|-------|-----------|
| **Q** | Response quality without tools | Q1–Q4 |
| **T** | Single-tool selection and parameter accuracy | T1–T6 |
| **C** | Tool chaining across multiple steps | C1–C5 |
| **L** | Long-context retention (7–10 turns) | L1–L3 |
| **M** | Multi-agent profile comparison | M1-A, M1-H, M2-A, M2-H |
| **F** | Framework tasks through real agents (Aurelia/Hermes) | F1–F7 |

### Scoring dimensions

| Code | What it measures | Scale |
|------|-----------------|-------|
| **QUAL** | Semantic quality of the response | 0–4 |
| **TOOL** | Tool selection and parameter accuracy | 0–4 |
| **LAT** | Latency score (lower latency = higher score) | 0–4 |
| **CTX** | Context retention across long conversations | 0–4 |

---

## Quick Start

```bash
git clone https://github.com/your-github-org/agent-benchmark-suite
cd agent-benchmark-suite
./setup.sh

# Run all series against a model
.venv/bin/python run.py --model qwen3.5:9b

# Run a specific series
.venv/bin/python run.py --model qwen3.5:9b --series T C

# Run specific scenarios
.venv/bin/python run.py --model gemma4:26b-a4b-it-q4_K_M --scenario Q1 T3 C2

# Enable thinking mode
.venv/bin/python run.py --model qwen3.5:9b --think

# Show summary of existing results
.venv/bin/python run.py --report

# Compare two models
.venv/bin/python compare.py --models qwen3.5:9b gemma4:26b-a4b-it-q4_K_M
```

**Prerequisites:** Python 3.11+, [uv](https://github.com/astral-sh/uv), Ollama running at `localhost:11434`.

---

## Running on Your Own Hardware

ABS uses Ollama directly. No cloud dependencies. Any machine with Ollama installed can run it.

```bash
# Confirm Ollama is running
curl http://localhost:11434/api/tags

# Pull a model, then benchmark it
ollama pull qwen3.5:9b
.venv/bin/python run.py --model qwen3.5:9b --runs 3

# For models that fit in less than 8 GB VRAM
.venv/bin/python run.py --model granite4.1:8b --runs 3

# For framework providers (requires Aurelia or Hermes running locally)
.venv/bin/python run.py --provider aurelia --series F Q L
.venv/bin/python run.py --provider hermes  --series F Q L
```

Results are written to `results/run_<SCENARIO>_<MODEL>.jsonl`.

```json
{
  "scenario_id": "T1",
  "series": "T",
  "run_idx": 0,
  "model": "qwen3.5:9b",
  "think": false,
  "latency_ms": 1842,
  "tok_per_s": 68.4,
  "tool_calls_count": 1,
  "loop_exhausted": false,
  "scores": {"TOOL": 4, "LAT": 4}
}
```

---

## Reference Hardware

All published results were produced on the same machine:

| Component | Spec |
|-----------|------|
| CPU | Intel Xeon E5-2696 v3 (18c / 36t) |
| RAM | 128 GB DDR4 ECC |
| GPU | 2x RTX 3060 12 GB (24 GB total VRAM) |
| Inference | Ollama — 100% local, no cloud |

A budget machine with a single RTX 3060 (12 GB) runs every model up to ~10B parameters at identical inference speed. The second GPU matters only for 17B+ models.

---

## Project Structure

```
agent-benchmark-suite/
├── abs/
│   ├── config.py              # RunConfig, ProviderConfig dataclasses
│   ├── scenario.py            # Scenario, Turn, ToolDef, ScoreSpec
│   ├── runner.py              # BenchmarkRunner — tool call loop with mock injection
│   ├── scorer.py              # Scoring functions (keyword_match, json_schema, tool_call, latency)
│   ├── reporter.py            # Results summary (rich table)
│   ├── framework_runner.py    # FrameworkRunner — real tools via Aurelia/Hermes
│   └── providers/
│       ├── base.py            # Provider protocol
│       ├── ollama.py          # Ollama OpenAI-compatible provider
│       ├── aurelia_provider.py
│       ├── hermes_provider.py
│       └── llama_server.py
├── scenarios/
│   ├── tools.py               # ToolDef sets per agent profile
│   ├── q_series.py            # Q1–Q4
│   ├── t_series.py            # T1–T6
│   ├── c_series.py            # C1–C5
│   ├── l_series.py            # L1–L3
│   ├── m_series.py            # M1-A, M1-H, M2-A, M2-H
│   └── f_series.py            # F1–F7 (real framework tasks)
├── run.py                     # Main CLI
├── compare.py                 # Side-by-side model comparison
├── overnight.sh               # Batch runner with retry and resume
├── results/                   # JSONL results per scenario/model
├── reports/                   # Analysis reports (in Portuguese)
└── tests/
    └── test_scorer.py         # 12 unit tests for scorer functions
```

---

## Using with Claude Code

This project includes a `CLAUDE.md` that gives Claude Code full context on architecture, commands, and how to add new scenarios.

```bash
claude    # Claude Code reads CLAUDE.md automatically
```

---

## Reports

Detailed analysis reports are in `reports/` (written in Portuguese). They cover:

- Full model rankings with per-series breakdowns
- Framework comparison: Aurelia vs Hermes
- Family analysis: Qwen3.5, Gemma4, Granite4.1
- Thinking mode experiment results
- Hardware cost/benefit analysis (budget build vs full server)

---

## License

MIT — see [LICENSE](LICENSE)

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) — especially the sections on adding new scenarios and new model providers.
