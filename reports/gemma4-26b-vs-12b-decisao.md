# Decisão: gemma4:26b vs gemma4-12b-unsloth
## Análise cirúrgica por cenário — qual trade-off justifica?

**Data:** 2026-06-04  
**Contexto:** Escolha do modelo de produção para agentes complexos (ex: Claudio)

---

## Comparação por cenário

```
Cenário    Peso   26b     12b      Δ      Vantagem
──────────────────────────────────────────────────────
M2-A        4.0   4.000   4.000   +0.000  = EMPATE
M2-H        4.0   4.000   4.000   +0.000  = EMPATE
M1-A        3.0   3.000   3.000   +0.000  = EMPATE
M1-H        3.0   3.000   3.000   +0.000  = EMPATE
T4          2.5   4.000   2.000   +2.000  26b ↑ DECISIVO
T5          2.5   4.000   4.000   +0.000  = EMPATE
T6          2.5   4.000   4.000   +0.000  = EMPATE
L1          2.0   4.000   4.000   +0.000  = EMPATE
L2          2.0   4.000   4.000   +0.000  = EMPATE
L3          2.0   3.000   2.333   +0.667  26b ↑
Q1          2.0   2.667   3.000   -0.333  12b ↑
T1          1.5   4.000   4.000   +0.000  = EMPATE
T2          1.5   4.000   4.000   +0.000  = EMPATE
T3          1.5   4.000   4.000   +0.000  = EMPATE
C1          1.5   4.000   4.000   +0.000  = EMPATE
C2          1.5   4.000   4.000   +0.000  = EMPATE
C3          1.5   2.667   4.000   -1.333  12b ↑ DECISIVO
C4          1.5   2.000   2.000   +0.000  = EMPATE
C5          1.5   4.000   4.000   +0.000  = EMPATE
Q2          1.0   4.000   3.000   +1.000  26b ↑
Q2v2        1.0   4.000   3.000   +1.000  26b ↑
Q3          1.0   2.667   4.000   -1.333  12b ↑
Q4          1.0   3.000   4.000   -1.000  12b ↑
──────────────────────────────────────────────────────
Diferença ponderada total: +0.073 a favor do 26b
Cenários: 26b ganha 4 | empate 15 | 12b ganha 4
```

---

## O que realmente diferencia os dois

### 26b ganha em:
- **T4** (peso 2.5): tool chaining complexo — output de uma ferramenta alimenta a próxima. Score 4.0 vs 2.0. É o diferencial mais importante.
- **L3** (peso 2.0): instrução longa e estruturada.
- **Q2/Q2v2** (peso 1.0): perguntas factuais específicas.

### 12b ganha em:
- **C3** (peso 1.5): raciocínio analítico em situação ambígua.
- **Q3/Q4** (peso 1.0): conhecimento factual amplo.
- **Q1** (peso 2.0): raciocínio longo — 12b mais cuidadoso aqui.

### O M-series é idêntico:
**Todos os 4 cenários M empatam exatamente.** Multi-turn, handoff de contexto, manutenção de estado — o critério mais crítico para agentes — é igual nos dois modelos.

---

## Métricas operacionais

| Métrica | gemma4:26b | gemma4-12b | Diferença |
|---------|-----------|------------|-----------|
| tok/s | **58.8** | 24.8 | 2.4× mais rápido |
| Latência média | **9.2s** | 15.9s | 1.7× mais rápido |
| VRAM | 17 GB | **7.1 GB** | +9.9 GB |
| Score ponderado | **3.604** | 3.531 | +0.073 |
| Score uniforme | 3.565 | 3.536 | +0.029 |

**O 26b é 2.4× mais rápido com margem de qualidade de apenas +0.073.**

---

## Análise da família Gemma4

Dentro da família, com pesos para agentes complexos:

```
gemma4:e4b   → 3.487  (9.6 GB,  58 tok/s)
gemma4-12b   → 3.531  (7.1 GB,  25 tok/s)
gemma4:26b   → 3.604  (17 GB,   59 tok/s)
```

Progressão clara: e4b < 12b < 26b. **Dentro da família Gemma4, maior é melhor para agentes complexos.**

O 26b combina o que nenhum modelo menor consegue simultaneamente:
- M=3.50 (igual ao 12b) — manutenção de contexto
- T=4.00 (superior ao 12b) — tool calling perfeito, inclusive T4
- L=3.67 (superior ao 12b) — instrução mais precisa
- 59 tok/s (superior ao 12b) — velocidade do MoE 4B ativos

---

## Decisão

### Escolha gemma4:26b quando:
- Pipeline usa tool chaining (T4-type: output de A alimenta B)
- Velocidade de resposta importa para o usuário final
- VRAM não é restrição (17 GB disponíveis)
- É o modelo principal de produção sem necessidade de segundo modelo simultâneo

### Escolha gemma4-12b quando:
- Tools são executadas de forma independente (T1-T3 type)
- VRAM é escassa (≤10 GB disponíveis)
- Velocidade de 25 tok/s é aceitável (~8s para 200 tokens)
- Precisa de segundo modelo carregado simultaneamente
- Raciocínio analítico profundo (C3, Q1) é prioritário

### Para o Claudio especificamente:
A decisão depende de uma pergunta operacional: **o Claudio usa tool chaining (T4)?**
- Se usa n8n para orquestrar tools encadeadas: **gemma4:26b**
- Se cada ferramenta é chamada de forma independente: **12b economiza 10 GB com qualidade equivalente**

---

*Dados: `results/bateria_final/`. Metodologia de pesos: `reports/ranking-ponderado-agentes-complexos.md`*
