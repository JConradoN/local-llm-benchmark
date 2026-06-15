# Caso de Uso 03 — Multi-agente e Orquestração
## Handoff de contexto, coordenação e pipelines complexos

**Fórmula:** `M×0.45 + T×0.30 + L×0.25`  
*(M = manutenção de estado multi-turn | T = tool calling confiável | L = segue instruções do orquestrador)*

---

## Ranking

```
#   Modelo                  Score  tok/s   M     T     L     VRAM
──────────────────────────────────────────────────────────────────────
1   gemma4:26b               3.69    59   3.50  4.00  3.67  17.0 GB ← líder claro
2   gemma4-12b-unsloth       3.54    25   3.50  3.67  3.44   7.1 GB
3   gemma4:e4b               3.50    57   3.25  4.00  3.33   9.6 GB
4   devstral-small-2:24b     3.47    21   3.00  4.00  3.67  15.0 GB
5   granite4.1:8b            3.46    52   3.17  4.00  3.33   5.3 GB
6   rnj-1:8b                 3.44    51   2.75  4.00  4.00   5.1 GB ← L=4.00
7   phi4-tools:14b           3.38    29   3.00  4.00  3.33   9.1 GB
8   qwen3.5:9b               3.35    45   2.75  4.00  3.67   6.6 GB
9   granite4.1:30b           3.35    17   3.00  4.00  3.22  17.0 GB
10  qwen3:14b                3.27    35   2.50  4.00  3.78   9.3 GB
```

---

## Análise

### gemma4:26b — o orquestrador ideal

Separação clara do segundo colocado (+0.15). O único modelo com M=3.50 + T=4.00 + L=3.67 em simultâneo. Para pipelines onde um agente mestre coordena sub-agentes:
- M=3.50: mantém estado e contexto de todo o pipeline
- T=4.00: delega chamadas de ferramenta sem erro
- L=3.67: interpreta corretamente as instruções vindas do pipeline

### devstral-small-2:24b — boa opção de sub-agente

M=3.00 e L=3.67 tornam o devstral um bom sub-agente especializado em tarefas de código dentro de um pipeline. Não é o orquestrador ideal (M mediano), mas como worker especializado é eficiente.

### rnj-1:8b — sub-agente com instrução perfeita

L=4.00 é o maior diferencial do rnj-1. Em pipelines onde o orquestrador precisa que cada sub-agente siga instruções com precisão absoluta (formato de output, constraints rígidos), o rnj-1:8b é o mais confiável. M=2.75 limita seu uso como orquestrador.

### Família Qwen3 — descartada para orquestração

M=2.50 em todos os tamanhos (8b, 14b, 27b). Em pipelines multi-turn, o Qwen3 perde o contexto entre os passos. Pode funcionar como sub-agente stateless (recebe contexto completo a cada chamada), mas não como orquestrador que mantém estado.

---

## Padrão de pipeline recomendado

```
Orquestrador:  gemma4:26b  (M=3.50, T=4.00, L=3.67)
               ↓
Sub-agente código:    qwen3:8b ou devstral-small-2:24b
Sub-agente instrução: rnj-1:8b (L=4.00)
Sub-agente rápido:    lfm2:24b-a2b (134 tok/s, para tarefas simples)
```

---

## Recomendação por cenário

| Cenário | Modelo | Por quê |
|---------|--------|---------|
| Orquestrador principal | `gemma4:26b` | Melhor combinação M+T+L |
| Sub-agente especializado | `devstral-small-2:24b` | L=3.67 + T=4.00 |
| Sub-agente com instrução rígida | `rnj-1:8b` | L=4.00 perfeito |
| Sub-agente batch rápido | `lfm2:24b-a2b` | 134 tok/s para tarefas independentes |
| Orquestrador com VRAM limitada | `gemma4:e4b` | M=3.25, T=4.00, 9.6 GB |

---

## Trade-offs

**gemma4:26b ocupa toda a VRAM**
Custo real: não é possível carregar um segundo modelo simultaneamente. Em pipelines que usam modelos especializados, o orquestrador carrega/descarrega sub-agentes sob demanda — latência extra de ~3-5s por troca de modelo.

**gemma4-12b-unsloth como alternativa ao 26b**
M=3.50 idêntico, mas T=3.67 (vs 4.00) — tool calling imperfeito pode causar falhas intermitentes em chamadas complexas de pipeline. Para pipelines simples: aceitável. Para pipelines críticos: risco.
