# Contributing to Agent Benchmark Suite

## Development Setup

```bash
git clone https://github.com/your-github-org/agent-benchmark-suite
cd agent-benchmark-suite
./setup.sh
ollama pull qwen3.5:9b
.venv/bin/python run.py --model qwen3.5:9b --series Q --runs 1
```

Run the test suite before any changes:

```bash
.venv/bin/python -m pytest tests/ -v
```

## Branch and PR Workflow

1. Fork the repo and create a branch from `main`
2. Branch naming: `scenario/<id>-<description>`, `provider/<name>`, `fix/<short-description>`
3. Keep commits focused — one logical change per commit
4. Open a pull request with a description of what changed and why
5. All CI checks must pass before review

## Adding a New Scenario

Scenarios live in `scenarios/<series>_series.py`. Each is a `Scenario` dataclass.

**Step 1 — Pick a series or create one:**

| Series | When to use |
|--------|-------------|
| Q | No tools — tests reasoning, format compliance, context retention |
| T | Single tool call — tests selection and parameter extraction |
| C | Multi-step tool chaining — tests planning and result interpretation |
| L | Long conversation — tests retention across 7–10 turns |
| M | Same task, different agent profiles — tests profile adaptation |
| F | Real framework tasks — requires Aurelia or Hermes running locally |

**Step 2 — Write the scenario:**

```python
Scenario(
    id="T7",
    series="T",
    name="Selection — file read",
    description="Should call file_read when asked to read a config file.",
    turns=[
        Turn(role="user", content="Read /etc/hosts and show me the contents."),
    ],
    tools=[FILE_READ_TOOL],       # from scenarios/tools.py
    score_spec=ScoreSpec(
        method="tool_call",
        expected_tool="file_read",
        expected_params={"path": "/etc/hosts"},
    ),
    mock_tool_responses={
        "file_read": '{"content": "127.0.0.1 localhost"}'
    },
    tags=["tool-selection", "file"],
)
```

**Step 3 — Register it:**

Add the scenario to the list in the series file. If it belongs to `ALL_SCENARIOS` (everything except F), it is automatically picked up. If you're adding a new series, update `scenarios/__init__.py` and `SERIES_MAP` in `run.py`.

**Step 4 — Validate:**

```bash
.venv/bin/python run.py --scenario T7 --model qwen3.5:9b --runs 1 --verbose
```

The scenario must complete without error and produce a score in the expected range.

**Step 5 — Add a test if the scenario uses a new scoring method:**

```bash
.venv/bin/python -m pytest tests/ -v
```

## Adding a New Model Provider

ABS uses Ollama directly for most tests. Framework providers (Aurelia, Hermes) are for F-series scenarios that require real tool execution.

**To add a new direct provider (llama.cpp-compatible, OpenAI-compatible, etc.):**

1. Create `abs/providers/<name>.py` implementing the `Provider` protocol from `abs/providers/base.py`
2. The `chat()` method must return a dict with: `content`, `tool_calls`, `latency_ms`, `eval_count`, `tok_per_s`
3. Register it in `run.py` under `--provider` choices

**To add a new framework provider:**

1. Implement `Provider` from `abs/providers/base.py`
2. The `complete(scenario, run_idx)` method must return a dict with: `final_output`, `tool_calls`, `latency_ms`
3. Register in `_build_framework_runner()` in `run.py`

## Adding a New Scoring Method

Scoring methods are in `abs/scorer.py`. The `score_response()` function dispatches on `scenario.score_spec.method`.

1. Add your method string to the `ScoringMethod` literal in `abs/scenario.py`
2. Add a handler branch in `score_response()` in `abs/scorer.py`
3. Add fields to `ScoreSpec` if needed
4. Add unit tests in `tests/test_scorer.py`

Current methods:

| Method | Used by | Returns |
|--------|---------|---------|
| `keyword_match` | Q, C, L, F series | `QUAL` 0–4 based on keyword coverage |
| `json_schema` | Q2, F2 | `QUAL` 0–4 based on required keys present |
| `tool_call` | T, C series | `TOOL` 0–4 based on tool name + params |
| `llm_judge` | Planned | `QUAL` from a separate judge model call |

## Running the Full Suite

To reproduce published results from scratch:

```bash
# Pre-run checklist
# 1. Stop any running agent frameworks to free VRAM
# 2. Verify VRAM is clear: nvidia-smi
# 3. Confirm Ollama is responding: curl http://localhost:11434/api/tags

ollama pull qwen3.5:9b
.venv/bin/python run.py --model qwen3.5:9b --runs 3

ollama pull granite4.1:8b
.venv/bin/python run.py --model granite4.1:8b --runs 3

# View consolidated report
.venv/bin/python run.py --report
```

Use `overnight.sh` for multi-model batch runs with automatic retry.

## Code Style

- Python 3.11+ type annotations on all public functions
- Dataclasses for configuration and data structures — no dicts as function signatures
- No mutation of scenario objects during a run — runners read them as immutable input
- Functions under 50 lines; files under 800 lines
- Error messages should be actionable: say what failed and how to fix it

## Reporting Issues

See the issue templates in `.github/ISSUE_TEMPLATE/`. When reporting a benchmark result that looks wrong, include:

- Model name and version (`ollama list`)
- Scenario ID
- Raw JSONL from `results/`
- `nvidia-smi` output at the time of the run

## Using Claude Code

```bash
claude    # Reads CLAUDE.md automatically — has full context on architecture and commands
```

Key pointers in CLAUDE.md: scoring scale, data flow, how to add scenarios and providers.
