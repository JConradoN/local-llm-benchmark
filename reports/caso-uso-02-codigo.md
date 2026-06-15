# Caso de Uso 02 — Código e Raciocínio Técnico
## Geração, análise e depuração de código

**Fórmula:** `C×0.50 + T×0.30 + Q×0.20`  
*(C = raciocínio analítico | T = precisão em chamadas estruturadas | Q = precisão factual/técnica)*

---

## Ranking

```
#   Modelo                  Score  tok/s   C     T     Q     VRAM
──────────────────────────────────────────────────────────────────────
1   qwen3:8b                 3.72    58   3.60  4.00  3.60   5.2 GB
2   qwen3.6:27b              3.72    18   3.60  4.00  3.60  17.0 GB
3   granite4.1:8b            3.69    52   3.60  4.00  3.47   5.3 GB
4   granite4.1:30b           3.68    17   3.60  4.00  3.40  17.0 GB
5   gemma4:e4b               3.65    57   3.60  4.00  3.27   9.6 GB
6   granite4.1:3b            3.61    95   3.60  4.00  3.07   2.1 GB
7   phi4-tools:14b           3.59    29   3.40  4.00  3.47   9.1 GB
8   gemma4-12b-unsloth       3.58    25   3.60  3.67  3.40   7.1 GB
9   devstral-small-2:24b     3.52    21   2.80  4.00  3.60  15.0 GB
10  lfm2:24b-a2b             3.52   134   3.60  3.33  3.60  14.0 GB
```

---

## Análise

### Empate no topo: qwen3:8b e qwen3.6:27b

Ambos com C=3.60, T=4.00, Q=3.60 — score idêntico (3.72). Para código, a família Qwen3 é a melhor desta bateria. A diferença é hardware: qwen3:8b usa 5.2 GB e roda a 58 tok/s; qwen3.6:27b usa 17 GB e roda a 18 tok/s. O 27b não adiciona qualidade — só consome mais recursos.

### Surpreendente: granite4.1:3b em #6 com 95 tok/s

C=3.60 e T=4.00 com apenas 2.1 GB. Para tarefas de código em hardware extremamente limitado ou como worker em pipeline multi-agente, o 3b entrega a mesma C e T que os líderes.

### devstral-small-2:24b — especialista em código mas C fraco

Treinado especificamente para código, mas C=2.80 é o mais baixo entre os competidores do topo. Isso sugere que o fine-tuning para código não necessariamente melhora o raciocínio analítico — pode até restringi-lo.

### lfm2:24b-a2b — rápido mas T imperfeito

134 tok/s é tentador para geração de código, mas T=3.33 significa que chamadas estruturadas (como function calling em pipelines de código) não são confiáveis.

---

## Recomendação por cenário

| Cenário | Modelo | Por quê |
|---------|--------|---------|
| Geração e revisão geral | `qwen3:8b` | Melhor score, 5.2 GB, 58 tok/s |
| Hardware <3 GB | `granite4.1:3b` | C=T=4.00, 2.1 GB, 95 tok/s |
| Análise arquitetural profunda | `qwen3.6:27b` | Igual ao 8b em qualidade — só vale se VRAM disponível |
| Geração rápida sem precisão | `lfm2:24b-a2b` | 134 tok/s, boa em C |
| Code review com raciocínio | `granite4.1:8b` | Q=3.47 (mais preciso factualmente) |

---

## Trade-offs

**qwen3:8b vs qwen3.6:27b**
- Score idêntico (3.72). O 27b usa 17 GB vs 5.2 GB.
- Não há justificativa de qualidade para o 27b em código.
- Use 8b. O 27b só faz sentido se já estiver carregado por outro motivo.

**qwen3:8b vs devstral-small-2:24b**
- devstral foi treinado para código mas tem C=2.80 — raciocínio inferior
- Para geração de código simples/template: devstral pode ser suficiente
- Para análise, debugging e arquitetura: qwen3:8b é superior

**Nota:** Para código, M-series é irrelevante — depuração de código é tarefa pontual, não multi-turn com handoff de estado.
