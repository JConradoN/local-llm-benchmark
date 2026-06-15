# Caso de Uso 01 — Chat Conversacional
## Melhor resposta, precisão factual e velocidade

**Fórmula:** `Q×0.40 + L×0.35 + tok/s_norm×0.25`  
*(Q = precisão factual | L = seguimento de instruções | tok/s normalizado para resposta percebida)*

---

## Ranking

```
#   Modelo                  Score  tok/s   Q     L     Obs
──────────────────────────────────────────────────────────────────
1   lfm2:24b-a2b             3.66   134   3.60  3.67  ← líder absoluto em chat
2   qwen3:8b                 3.09    58   3.60  3.56
3   gemma4:26b               3.00    59   3.27  3.67  ← melhor L da bateria
4   rnj-1:8b                 2.96    51   3.00  4.00  ← L=4.00 perfeito
5   granite4.1:3b            2.94    95   3.07  3.00
6   qwen3:14b                2.93    35   3.40  3.78  ← melhor L instrução precisa
7   granite4.1:8b            2.91    52   3.47  3.33
8   gemma4:e4b  (prod)       2.87    57   3.27  3.33
9   qwen3.5:9b               2.87    45   2.60  3.67
10  qwen3.6:27b              2.85    18   3.60  3.33
```

---

## Análise

### Destaque absoluto: lfm2:24b-a2b

134 tok/s com Q=3.60 e L=3.67 — o modelo mais rápido e preciso para chat puro. A arquitetura SSM da Liquid AI foi otimizada exatamente para esse cenário: respostas rápidas e consistentes em conversas sem acúmulo de estado complexo.

**Limitação crítica:** M=2.50 — não serve para conversas longas onde o contexto acumula.

### Para chat com histórico: gemma4:26b

Quando a conversa se estende por muitos turnos, o L=3.67 (melhor da bateria) e o M=3.50 do gemma4:26b garantem consistência. O lfm2 colapsa em multi-turn; o gemma4:26b mantém.

### Surpresa: rnj-1:8b com L=4.00 perfeito

O único modelo com L=4.00 — segue instruções com precisão absoluta. Para chatbots com prompts de sistema rígidos (ex: "responda sempre em bullet points", "nunca mencione X"), o rnj-1:8b é o mais confiável.

---

## Recomendação por cenário

| Cenário | Modelo | Por quê |
|---------|--------|---------|
| Chat de perguntas rápidas | `lfm2:24b-a2b` | 134 tok/s, Q e L altos |
| Chat com histórico longo | `gemma4:26b` | M=3.50 + L=3.67 |
| Bot com instruções rígidas | `rnj-1:8b` | L=4.00 perfeito |
| Chat com raciocínio profundo | `qwen3:8b` | Q=3.60 + C=3.60 |
| Hardware limitado (~5 GB) | `granite4.1:3b` | 95 tok/s, 2.1 GB |

---

## Trade-offs

**lfm2:24b-a2b vs gemma4:26b**
- lfm2 é 2.3× mais rápido (134 vs 59 tok/s)
- gemma4:26b suporta conversas longas (M=3.50 vs M=2.50)
- Para sessões curtas e independentes: lfm2. Para sessões longas: gemma4:26b.

**qwen3:8b vs qwen3:14b**
- 14b tem L=3.78 (melhor instrução) mas 35 tok/s vs 58 tok/s do 8b
- 8b tem Q=3.60 idêntico e é 1.7× mais rápido
- Único ganho do 14b: instrução mais precisa. Custo: velocidade.
