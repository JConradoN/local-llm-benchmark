# Caso de Uso 04 — Edge Cases e Robustez
## Comportamento sob pressão, cenários difíceis, sem colapso

**Fórmula:** `C×0.40 + M×0.40 + Q×0.20`  
*(C = raciocínio em situações ambíguas | M = manutenção sob multi-turn complexo | Q = não alucinar sob pressão)*

---

## Ranking

```
#   Modelo                  Score  tok/s   C     M     Q
──────────────────────────────────────────────────────────────
1   gemma4-12b-unsloth       3.52    25   3.60  3.50  3.40
2   granite4.1:8b            3.40    52   3.60  3.17  3.47
3   gemma4:e4b               3.39    57   3.60  3.25  3.27
4   gemma4:26b               3.39    59   3.33  3.50  3.27
5   granite4.1:30b           3.32    17   3.60  3.00  3.40
6   ministral-3:8b           3.31    50   3.60  3.25  2.87
7   phi4-tools:14b           3.25    29   3.40  3.00  3.47
8   qwen3:8b                 3.16    58   3.60  2.50  3.60
9   qwen3.6:27b              3.16    18   3.60  2.50  3.60
10  lfm2:24b-a2b             3.16   134   3.60  2.50  3.60
```

---

## Análise

### O que "edge case" significa no ABS

- **Q1:** raciocínio de múltiplos passos sobre hardware de IA — exige síntese de conhecimento técnico profundo
- **M2-A / M2-H:** handoff entre agente e humano com histórico acumulado — onde modelos "esquecem" o que foi acordado
- **T4-T6:** encadeamento de tools onde o output de uma alimenta a próxima
- **C4-C5:** análise de situações ambíguas onde não há resposta óbvia

### gemma4-12b-unsloth — o mais robusto

Único modelo com C=3.60 + M=3.50 simultaneamente. Não colapsa em raciocínio complexo nem perde estado em conversas difíceis. Para sistemas onde falha é custosa (automação crítica, decisões com consequência), o 12b oferece a melhor combinação.

### Por que o Qwen3 falha em edge cases

C=3.60 mas M=2.50. O modelo raciocina bem em cada turno isolado, mas perde o fio da conversa em cenários multi-step. Em um cenário de escalada (ex: "se X então Y, caso contrário Z, levando em conta o que foi dito antes"), o Qwen3 esquece as premissas anteriores.

### granite4.1:8b — robusto e eficiente

C=3.60, Q=3.47 com apenas 5.3 GB. O Q=3.47 (o mais alto entre os eficientes) significa que sob pressão o modelo não inventa fatos — importante em edge cases onde o sistema pode ser tentado a "completar" informações ausentes.

---

## Recomendação por cenário

| Cenário | Modelo | Por quê |
|---------|--------|---------|
| Automação crítica | `gemma4-12b-unsloth` | Melhor C+M combinados |
| Edge cases com raciocínio | `gemma4:26b` | M=3.50 + C=3.33 balanceado |
| Anti-alucinação sob pressão | `granite4.1:8b` | Q=3.47, não inventa |
| Fallback rápido | `granite4.1:3b` | 95 tok/s, C=3.60 |
| Cenário de código complexo | `qwen3:8b` | C=Q=3.60, aceitar M fraco |

---

## Trade-offs

**gemma4-12b (3.52) vs gemma4:26b (3.39)**
Em edge cases, o 12b supera o 26b — C=3.60 vs C=3.33. Para raciocínio complexo e anti-colapso, o 12b é a escolha. O 26b compensa com velocidade e melhor multi-agent (caso de uso 03).

**Modelos com C=3.60 mas M=2.50**
qwen3:8b, qwen3.6:27b, lfm2:24b — excelente em cada turno, colapsam em multi-step. Para edge cases que são consultas pontuais (uma pergunta difícil): adequados. Para edge cases em conversas longas: inadequados.
