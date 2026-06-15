# Caso de Uso 05 — Eficiência (Qualidade por VRAM)
## Melhor custo-benefício para hardware limitado

**Fórmula:** `agent_score / VRAM_GB`  
*(maximizar qualidade de agente por GB de VRAM ocupado)*

---

## Ranking

```
#   Modelo                  Efic.  Agent  VRAM    tok/s   M     T
──────────────────────────────────────────────────────────────────────
1   granite4.1:3b            1.433  3.01  2.1 GB   95    2.58  4.00
2   rnj-1:8b                 0.639  3.26  5.1 GB   51    2.75  4.00
3   granite4.1:8b            0.634  3.36  5.3 GB   52    3.17  4.00
4   qwen3:8b                 0.617  3.21  5.2 GB   58    2.50  4.00
5   granite4.1:3b+8b juntos  —      —     7.4 GB   —     —     —
6   gemma4-12b-unsloth       0.493  3.50  7.1 GB   25    3.50  3.67
7   qwen3.5:9b               0.480  3.17  6.6 GB   45    2.75  4.00
8   phi4-tools:14b           0.357  3.25  9.1 GB   29    3.00  4.00
9   gemma4:e4b               0.350  3.36  9.6 GB   57    3.25  4.00
10  devstral-small-2:24b     0.219  3.21 15.0 GB   21    3.00  4.00
```

---

## Análise

### granite4.1:3b — campeão absoluto de eficiência

Agent score de 3.01 com apenas 2.1 GB de VRAM. Índice 1.433 — mais que o dobro do segundo colocado. Para qualquer sistema com restrição severa de hardware (single RTX 3060 partilhado, edge device, servidor de baixo custo), o 3b entrega T=4.00 e C=3.60.

**Limitação:** M=2.58 — não é um agente conversacional robusto. Ideal para tarefas pontais.

### A combinação imbatível: granite4.1:3b + granite4.1:8b

Com 7.4 GB total, você tem dois modelos da mesma família carregados simultaneamente:
- granite4.1:3b como worker rápido (95 tok/s) para tarefas simples
- granite4.1:8b como modelo principal (52 tok/s) para raciocínio
- Ambos com T=4.00, mesma família (comportamento previsível)

### Para eficiência COM multi-turn: gemma4-12b-unsloth

O melhor agent score da bateria (3.50) em 7.1 GB. Índice 0.493 — aceitável se M alto for prioridade. Para sistemas que precisam de conversa longa E hardware controlado, é a melhor opção abaixo de 10 GB.

### Zona de baixa eficiência: modelos >14 GB

devstral (15 GB, índice 0.219), gemma4:26b (17 GB, índice 0.204), granite4.1:30b (17 GB, índice 0.192). Esses modelos fazem sentido apenas quando a VRAM está disponível e qualidade absoluta é prioridade — não quando a métrica é qualidade por GB.

---

## Mapa de hardware

| VRAM disponível | Estratégia | Modelos |
|----------------|-----------|---------|
| ≤ 4 GB | Single pequeno | granite4.1:3b |
| 4-8 GB | Single eficiente | granite4.1:8b, qwen3:8b, rnj-1:8b |
| 8-12 GB | Single com qualidade | gemma4-12b-unsloth, phi4-tools, gemma4:e4b |
| 12-16 GB | Dual pequeno | granite4.1:3b + granite4.1:8b |
| 16-20 GB | Dual médio | gemma4:e4b + qwen3:8b |
| 20-24 GB | Modelo grande único | gemma4:26b, granite4.1:30b |
| 24 GB (dual RTX 3060) | Melhor combinação | gemma4:26b OU dual-model |

---

## Recomendação por cenário

| Cenário | Modelo | Eficiência |
|---------|--------|-----------|
| Edge / hardware mínimo | `granite4.1:3b` | 1.433 |
| Single GPU 8-10 GB | `granite4.1:8b` | 0.634 |
| Single GPU com M alto | `gemma4-12b-unsloth` | 0.493 |
| Dual GPU produção | `gemma4:26b` | qualidade > eficiência |
| Dual GPU econômico | `gemma4:e4b + qwen3:8b` | ~14.8 GB total |

---

## Trade-offs

**Eficiência vs qualidade de agente**
O granite4.1:3b tem eficiência 7× superior ao gemma4:26b, mas agent score inferior (3.01 vs 3.47). Para pipelines multi-step críticos, a diferença de 0.46 pontos importa. Para tarefas simples e repetitivas, o 3b é imbatível.

**gemma4-12b-unsloth: o ponto de equilíbrio**
Melhor agent score (3.50), VRAM moderada (7.1 GB), índice razoável (0.493). É o modelo "goldilocks" quando a restrição não é severa mas VRAM tampouco é ilimitada.
