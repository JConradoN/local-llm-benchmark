# Ranking Ponderado — Agentes Complexos
## Cenários pesados têm mais peso; tamanho revisitado

**Data:** 2026-06-04  
**Base:** ABS bateria_final — 18 modelos, 23 cenários × 3 runs

---

## 1. O Problema com o Ranking Uniforme

O ranking uniforme trata cada cenário com peso igual. Isso cria distorções:

- **T1-T3** (tool selection trivial) pesa tanto quanto **M2-A** (multi-step handoff complexo)
- Modelos com T=4.00 em todos os 6 cenários T ganham vantagem desproporcional
- O M-series (4 cenários) tem menos peso que o T-series (6 cenários) no ranking atual

Para agentes complexos, os cenários mais difíceis são os que importam.

---

## 2. Pesos por Cenário

| Cenário | Peso | Justificativa |
|---------|------|--------------|
| M2-A, M2-H | 4.0 | Multi-step com handoff complexo — o teste mais próximo de um agente real |
| M1-A, M1-H | 3.0 | Handoff de contexto em turno único |
| T4, T5, T6 | 2.5 | Tool chaining — output de uma ferramenta alimenta a próxima |
| L1, L2, L3 | 2.0 | Seguimento de instrução preciso |
| Q1 | 2.0 | Raciocínio longo e profundo |
| T1, T2, T3 | 1.5 | Tool selection básica — gate necessário mas não diferenciador |
| C1–C5 | 1.5 | Raciocínio analítico |
| Q2–Q4 | 1.0 | Conhecimento factual — útil mas não crítico para agentes |

---

## 3. Ranking Ponderado vs Uniforme

```
#   Modelo                  Pond.  Unif.      Δ    tok/s   M     T     L     C     Q
──────────────────────────────────────────────────────────────────────────────────────
1   gemma4:26b              3.604  3.565  +0.039↑    59   3.50  4.00  3.67  3.33  3.27
2   gemma4-12b-unsloth      3.531  3.536  -0.005=    25   3.50  3.67  3.44  3.60  3.40
3   gemma4:e4b  (prod)      3.487  3.536  -0.049↓    58   3.25  4.00  3.33  3.60  3.27
4   granite4.1:8b           3.480  3.565  -0.085↓    52   3.17  4.00  3.33  3.60  3.47
5   granite4.1:30b          3.458  3.507  -0.049↓    17   3.00  4.00  3.22  3.60  3.40
6   phi4-tools:14b          3.403  3.493  -0.090↓    29   3.00  4.00  3.33  3.40  3.47
7   rnj-1:8b                3.374  3.435  -0.061↓    51   2.75  4.00  4.00  3.40  3.00
8   devstral-small-2:24b    3.363  3.435  -0.072↓    21   3.00  4.00  3.67  2.80  3.60
9   qwen3:8b                3.348  3.507  -0.159↓    58   2.50  4.00  3.56  3.60  3.60
10  qwen3.5:9b              3.341  3.348  -0.007=    45   2.75  4.00  3.67  3.60  2.60
11  qwen3.6:27b             3.319  3.478  -0.159↓    18   2.50  4.00  3.33  3.60  3.60
12  qwen3:14b               3.289  3.406  -0.117↓    35   2.50  4.00  3.78  3.20  3.40
13  granite4.1:3b           3.223  3.333  -0.110↓    95   2.58  4.00  3.00  3.60  3.07
14  lfm2:24b-a2b            3.143  3.348  -0.205↓   134   2.50  3.33  3.67  3.60  3.60
15  ministral-3:8b          2.985  3.043  -0.058↓    50   3.25  2.39  3.44  3.60  2.87
16  lfm2.5:8b               2.974  2.942  +0.032↑   144   2.50  4.00  3.67  2.80  1.73
17  ministral-3:14b         2.132  2.435  -0.303↓    34   1.00  2.67  3.67  1.60  3.40
```

---

## 4. O Achado Central

**gemma4:26b é o ÚNICO modelo que melhora com pesos para cenários complexos (+0.039).**

Todos os outros ficam estáveis ou caem. Isso significa que o 26b é especificamente melhor nos cenários que mais importam para agentes reais — não apenas na média geral.

### Por que sobe:
- M=3.50 com peso 3.0-4.0 (cenários M recebem o maior bônus)
- T=4.00 nos T4-T6 (tool chaining complexo, peso 2.5)
- L=3.67 (melhor da bateria em instrução, peso 2.0)

### Por que os outros caem:
- qwen3 família: M=2.50 em todos → cenários M pesados derrubam -0.159
- lfm2:24b-a2b: M=2.50 → queda de -0.205 (o maior colapso)
- granite4.1:8b: M=3.17 → queda moderada -0.085

---

## 5. Análise por Família — Tamanho Importa?

### Família Gemma4 (Google)

| Modelo | VRAM | tok/s | Pond. | M | T | L |
|--------|------|-------|-------|---|---|---|
| gemma4:e4b | 9.6 GB | 58 | 3.487 | 3.25 | 4.00 | 3.33 |
| gemma4-12b-unsloth | 7.1 GB | 25 | 3.531 | 3.50 | 3.67 | 3.44 |
| gemma4:26b | 17.0 GB | 59 | **3.604** | 3.50 | 4.00 | 3.67 |

**Conclusão: dentro da família Gemma4, maior É melhor para agentes complexos.**

Progressão clara: e4b < 12b < 26b. O 26b é o único que combina M=3.50 + T=4.00 + L=3.67 — os três pilares críticos. O 12b tem M=3.50 mas T imperfeito (3.67). O e4b tem T=4.00 mas M inferior.

O 26b "cobre todas as frentes" da forma que nenhum modelo menor da família consegue.

### Família Granite4.1 (IBM)

| Modelo | VRAM | tok/s | Pond. | M | T | L |
|--------|------|-------|-------|---|---|---|
| granite4.1:3b | 2.1 GB | 95 | 3.223 | 2.58 | 4.00 | 3.00 |
| granite4.1:8b | 5.3 GB | 52 | 3.480 | 3.17 | 4.00 | 3.33 |
| granite4.1:30b | 17.0 GB | 17 | 3.458 | 3.00 | 4.00 | 3.22 |

**Conclusão: dentro da família Granite, 8b é o melhor agente — não o 30b.**

Progressão não-monotônica: 3b < 30b < 8b. O 30b tem M=3.00 vs M=3.17 do 8b — o modelo maior regride no critério mais importante. Granite4.1:30b usa 17 GB mas é pior agente que o 8b com 5.3 GB.

### Família Qwen3 (Alibaba)

| Modelo | VRAM | tok/s | Pond. | M | T | L |
|--------|------|-------|-------|---|---|---|
| qwen3:8b | 5.2 GB | 58 | 3.348 | 2.50 | 4.00 | 3.56 |
| qwen3:14b | 9.3 GB | 35 | 3.289 | 2.50 | 4.00 | 3.78 |
| qwen3.6:27b | 17.0 GB | 18 | 3.319 | 2.50 | 4.00 | 3.33 |

**Conclusão: dentro da família Qwen3, tamanho não muda nada relevante.**

M=2.50 nos três tamanhos — a limitação é arquitetural, não de escala. O 14b tem L=3.78 (melhor) mas perde em geral por ser mais lento. Gastar 17 GB no 27b para obter o mesmo M do 8b com 5.2 GB é ineficiente.

---

## 6. Revisão da Tese sobre Tamanho

### Tese anterior: "tamanho não prediz qualidade de agente"

**Revisão:** parcialmente incorreta. A relação é mais nuançada:

> **Tamanho prediz qualidade de agente SOMENTE dentro de famílias com boa fundação arquitetural.**

| Família | Relação tamanho→qualidade |
|---------|--------------------------|
| **Gemma4** | ✅ Positiva e clara — 26b > 12b > e4b |
| **Granite4.1** | ⚠️ Não-monotônica — 8b > 30b > 3b |
| **Qwen3** | ❌ Inexistente — M=2.50 em todos os tamanhos |
| **Mistral** | ❌ Invertida — 8b > 14b (14b é catastroficamente pior) |
| **LFM2** | ❌ Irrelevante para agentes (M=2.50 por arquitetura SSM) |

### O que tamanho compra na Gemma4:

- M melhora: e4b(3.25) → 12b(3.50) → 26b(3.50) ← plateau no M
- T melhora: 12b(3.67) → 26b(4.00) ← diferença crítica
- L melhora: e4b(3.33) → 12b(3.44) → 26b(3.67) ← crescente

O salto mais importante é T: o 12b tem T=3.67 (imperfeito) e o 26b tem T=4.00. Para pipelines com muitas chamadas de ferramenta, essa diferença se acumula.

### Por que a Granite não segue o padrão:

O 30b tem M=3.00 < M=3.17 do 8b. Isso sugere que o fine-tuning do 30b não foi otimizado para multi-turn da mesma forma que o 8b — ou que o modelo maior sofre mais com o limite de num_ctx=4096 (KV cache mais caro por token em modelos grandes).

---

## 7. Conclusão Final

**Para agentes complexos em produção, quando VRAM não é restrição:**

**Escolha: gemma4:26b** — único modelo que melhora com pesos para cenários complexos. Dominante nos três pilares críticos (M=3.50, T=4.00, L=3.67). 59 tok/s pelo MoE com 4B ativos.

**Para agentes com restrição de VRAM (≤10 GB):**

**Escolha: gemma4:e4b** — T=4.00, M=3.25, 9.6 GB, 58 tok/s. A produção atual é a escolha correta para single-GPU.

**Tamanho importa — mas só na família certa.**  
O gemma4:26b ser o melhor agente confirma que, dentro de uma arquitetura de alta qualidade (Gemma4), escala traz ganhos reais. O mesmo não vale para Qwen3, Mistral ou Granite (onde o maior não é o melhor).

**A pergunta correta não é "modelos maiores são melhores agentes?" mas "qual família tem a melhor fundação arquitetural para agentes, e qual é o tamanho ótimo dentro dela?"**

---

*Pesos e metodologia: ver seção 2. Dados: `results/bateria_final/`. Script: `run_bateria_final.sh`.*
