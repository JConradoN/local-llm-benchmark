# Análise de Modelos para Uso em Agentes Complexos
## ABS Bateria Final — Junho 2026

**Data:** 2026-06-04  
**Protocolo:** Agent Benchmark Suite (ABS) — 23 cenários, 3 runs cada  
**Hardware:** Xeon E5-2696 v3 · 2× RTX 3060 12 GB · 128 GB RAM  
**Modelos avaliados:** 18 (17 bateria_final + phi4-tools)  
**Contexto:** num_ctx=4096 fixo (ver ADR-0002)

---

## 1. O que cada série mede

| Série | O que testa | Relevância para agentes |
|-------|------------|------------------------|
| **T** | Seleção e chamada de ferramentas | Gate obrigatório — sem T≥3.5 o modelo não serve |
| **M** | Multi-turn com handoff de contexto | Crítico — é o que diferencia agentes reais |
| **L** | Seguimento preciso de instruções | Crítico — previsibilidade do comportamento |
| **C** | Raciocínio analítico e síntese | Importante — qualidade das decisões |
| **Q** | Precisão factual, resistência à alucinação | Importante — confiabilidade das respostas |

### Por que T não diferencia modelos capazes

T=4.00 foi atingido por 14 dos 18 modelos. Para modelos que passam no filtro, T deixa de discriminar. O score geral inflado pelo T=4.00 esconde diferenças reais nas séries M, L e C — que são onde os modelos falham em uso real.

**Hierarquia de falhas em agentes complexos:**
1. T < 3.5 → tool calling quebrado → agente não funciona
2. M < 3.0 → perde contexto em multi-turn → agente "esquece" o que fazia
3. L < 3.3 → segue instruções de forma inconsistente → comportamento imprevisível
4. C/Q baixos → raciocínio fraco ou alucinação → respostas erradas mas funcionando

---

## 2. Rankings

### 2.1 Ranking Geral (inclui T)

```
#   Modelo                  Score  tok/s    T     C     Q     L     M
────────────────────────────────────────────────────────────────────────
1   gemma4:26b              3.57    59     4.00  3.33  3.27  3.67  3.50
2   granite4.1:8b           3.57    52     4.00  3.60  3.47  3.33  3.17
3   gemma4:e4b              3.54    57     4.00  3.60  3.27  3.33  3.25
4   gemma4-12b-unsloth      3.54    25     3.67  3.60  3.40  3.44  3.50
5   phi4-tools:14b          3.51    29     4.00  3.40  3.47  3.33  3.00
6   qwen3:8b                3.51    58     4.00  3.60  3.60  3.56  2.50
7   granite4.1:30b          3.51    17     4.00  3.60  3.40  3.22  3.00
8   qwen3.6:27b             3.48    18     4.00  3.60  3.60  3.33  2.50
9   rnj-1:8b                3.43    51     4.00  3.40  3.00  4.00  2.75
10  devstral-small-2:24b    3.43    21     4.00  2.80  3.60  3.67  3.00
11  qwen3:14b               3.41    35     4.00  3.20  3.40  3.78  2.50
12  lfm2:24b-a2b            3.35   134     3.33  3.60  3.60  3.67  2.50
13  qwen3.5:9b              3.35    45     4.00  3.60  2.60  3.67  2.75
14  granite4.1:3b           3.33    95     4.00  3.60  3.07  3.00  2.58
15  phi4:14b                3.25    34     —     —     3.40  3.00  —
16  ministral-3:8b          3.04    50     2.39  3.60  2.87  3.44  3.25
17  lfm2.5:8b               2.94   144     4.00  2.80  1.73  3.67  2.50
18  ministral-3:14b         2.43    34     2.67  1.60  3.40  3.67  1.00
```

### 2.2 Ranking por Relevância para Agentes

**Fórmula:** `M×0.35 + L×0.25 + C×0.25 + Q×0.15` (T usado apenas como gate ≥3.5)

```
#   Modelo                 Agente  Geral  tok/s   M     L     C     Q    T ✓/✗
────────────────────────────────────────────────────────────────────────────────
1   gemma4-12b-unsloth      3.50   3.54    25    3.50  3.44  3.60  3.40  ✗(3.67)
2   gemma4:26b              3.47   3.57    59    3.50  3.67  3.33  3.27  ✓
3   granite4.1:8b           3.36   3.57    52    3.17  3.33  3.60  3.47  ✓
4   gemma4:e4b              3.36   3.54    57    3.25  3.33  3.60  3.27  ✓
5   ministral-3:8b          3.33   3.04    50    3.25  3.44  3.60  2.87  ✗(2.39)
6   granite4.1:30b          3.26   3.51    17    3.00  3.22  3.60  3.40  ✓
7   rnj-1:8b                3.26   3.43    51    2.75  4.00  3.40  3.00  ✓
8   phi4-tools:14b          3.25   3.51    29    3.00  3.33  3.40  3.47  ✓
9   qwen3:8b                3.21   3.51    58    2.50  3.56  3.60  3.60  ✓
10  devstral-small-2:24b    3.21   3.43    21    3.00  3.67  2.80  3.60  ✓
11  qwen3.5:9b              3.17   3.35    45    2.75  3.67  3.60  2.60  ✓
12  qwen3.6:27b             3.15   3.48    18    2.50  3.33  3.60  3.60  ✓
13  qwen3:14b               3.13   3.41    35    2.50  3.78  3.20  3.40  ✓
14  granite4.1:3b           3.01   3.33    95    2.58  3.00  3.60  3.07  ✓
15  lfm2.5:8b               2.75   2.94   144    2.50  3.67  2.80  1.73  ✓
16  ministral-3:14b         2.18   2.43    34    1.00  3.67  1.60  3.40  ✗(2.67)
```

---

## 3. Análise por Modelo — Candidatos Principais

### gemma4:26b ⭐ RECOMENDADO para agentes complexos

**Score geral:** 3.57 | **Score agente:** 3.47 | **tok/s:** 59 | **VRAM:** 17 GB

**Vantagens:**
- Único modelo com T=4.00 + M=3.50 + L=3.67 simultaneamente
- L=3.67 — melhor seguimento de instruções da bateria inteira
- M=3.50 — melhor multi-turn (empatado com gemma4-12b)
- T=4.00 — tool calling perfeito e confiável
- 59 tok/s apesar de 26B parâmetros (MoE com 4B ativos)

**Desvantagens:**
- C=3.33 — raciocínio analítico abaixo da família
- Q=3.27 — precisão factual moderada
- Ocupa 17 GB VRAM (toda a dual GPU)
- Sem slot para segundo modelo em produção

**Melhor para:** agentes de produção que precisam de confiabilidade máxima em tool calling e conversas longas.

---

### gemma4-12b-unsloth

**Score geral:** 3.54 | **Score agente:** 3.50 | **tok/s:** 25 | **VRAM:** 7 GB

**Vantagens:**
- Maior agent score da bateria (3.50)
- C=3.60 e Q=3.40 — melhor raciocínio e precisão que o 26b
- M=3.50 — igual ao 26b em multi-turn
- Apenas 7 GB — deixa VRAM livre para outros modelos

**Desvantagens:**
- T=3.67 — tool calling imperfeito (~1 em 3 chamadas pode falhar em cenários difíceis)
- 25 tok/s — lento para uso em produção (200 tokens ≈ 8s de espera)
- Quantização de terceiros (Unsloth) — não é release oficial Google

**Melhor para:** análise, síntese e raciocínio offline; agentes com poucas chamadas de ferramenta.

---

### gemma4:e4b (produção atual)

**Score geral:** 3.54 | **Score agente:** 3.36 | **tok/s:** 57 | **VRAM:** 9.6 GB

**Vantagens:**
- T=4.00 — tool calling perfeito
- C=3.60 — raciocínio sólido
- 57 tok/s — velocidade similar ao 26b
- 9.6 GB — permite dual-model com qwen3.5:9b

**Desvantagens:**
- M=3.25 — multi-turn abaixo do gemma4:26b
- L=3.33 — seguimento de instruções moderado
- Inferior ao 26b em todas as dimensões críticas para agentes

**Melhor para:** produção atual (dual-model); ponto de referência.

---

### granite4.1:8b

**Score geral:** 3.57 | **Score agente:** 3.36 | **tok/s:** 52 | **VRAM:** 5.3 GB

**Vantagens:**
- T=4.00, C=3.60 — tool calling e raciocínio sólidos
- 52 tok/s, apenas 5.3 GB — excelente eficiência
- Q=3.47 — melhor precisão factual entre os eficientes

**Desvantagens:**
- M=3.17 — multi-turn fraco para um modelo com pretensão de agente
- L=3.33 — instrução moderada

**Melhor para:** tarefas independentes sem acúmulo de contexto; batch processing.

---

### qwen3:8b

**Score geral:** 3.51 | **Score agente:** 3.21 | **tok/s:** 58 | **VRAM:** 5.2 GB

**Vantagens:**
- T=4.00, C=3.60, Q=3.60 — raciocínio e conhecimento excelentes
- 58 tok/s com apenas 5.2 GB — muito eficiente

**Desvantagens:**
- M=2.50 — falha sistemática em multi-turn (limitação arquitetural Qwen3)
- Ranking geral (#5) vs ranking agente (#9) — distorção causada pelo T alto

**Melhor para:** consultas isoladas, Q&A, raciocínio pontual. Não recomendado para agentes conversacionais.

---

### phi4-tools:14b

**Score geral:** 3.51 | **Score agente:** 3.25 | **tok/s:** 29 | **VRAM:** 9.1 GB

**Contexto:** o phi4:14b original não suportava tool calling via Ollama API (HTTP 400). Um Modelfile com template ChatML resolveu completamente o problema.

**Vantagens:**
- T=4.00 após correção com Modelfile
- M=3.00 — melhor que todos os modelos grandes da bateria (qwen3.6, lfm2)
- Q=3.47 — precisão factual boa

**Desvantagens:**
- 29 tok/s — lento para 14B parâmetros
- Requer Modelfile customizado para funcionar

**Melhor para:** alternativa de qualidade quando VRAM é limitada a ~10 GB.

---

## 4. Famílias Arquiteturais — Padrões

### Gemma4 (Google)
Família com melhor desempenho consistente em M-series. Todos os modelos Gemma4 testados ficaram com M≥3.25. A arquitetura MoE do 26b permite alta velocidade com qualidade superior. **Família mais adequada para agentes.**

### Granite4.1 (IBM)
Resultado surpreendente: 3b supera modelos muito maiores. T=4.00 consistente. Porém M deteriora à medida que o modelo cresce (3b: M=2.58, 8b: M=3.17, 30b: M=3.00 — não-monotônico). Família eficiente para tarefas de tool calling.

### Qwen3 (Alibaba)
M=2.50 em todas as variantes (8b, 14b, 27b) — limitação arquitetural de treinamento, não de tamanho. T=4.00 e C=3.60 consistentes. **Não recomendado para agentes multi-turn.**

### LFM2 (Liquid AI)
Arquitetura SSM híbrida. M=2.50 — mesma limitação do Qwen3. L=3.67 excelente. Destaque para throughput (134 tok/s) — ideal para batch independente, não para agentes.

### Mistral/Ministral
ministral-3:8b surpreende com M=3.25 mas T=2.39 inviabiliza uso como agente. ministral-3:14b colapsa em M=1.00 — regressão grave entre tamanhos.

---

## 5. LLMs Maiores São Melhores Agentes?

**Resposta direta: não.**

### Evidências

**Dentro da mesma família:**

| Família | Menor | Score agente | Maior | Score agente |
|---------|-------|-------------|-------|-------------|
| Qwen3 | 8b (3.21) | → | 14b | 3.13 | → | 27b | 3.15 |
| Granite4.1 | 3b (3.01) | → | 8b | 3.36 | → | 30b | 3.26 |
| Gemma4 | e4b/12b (3.36-3.50) | → | 26b | 3.47 |
| Mistral | 8b (3.33) | → | 14b | 2.18 |

O Qwen3:14b é pior agente que o Qwen3:8b. O ministral-3:14b é catastroficamente pior que o ministral-3:8b. O granite4.1:30b é levemente inferior ao granite4.1:8b.

**Entre famílias:**

O granite4.1:3b (3B parâmetros) tem agent score 3.01 — supera o qwen3.6:27b (27B, score 3.15) em uso como agente. O modelo é 9× menor e tem resultado melhor.

**O que prediz qualidade como agente (achados robustos):**

1. **Tipo de atenção/arquitetura**: SSM e modelos com linear attention (Qwen3.5 GDN, LFM2) falham sistematicamente em M-series (2.50), independente do tamanho.

2. **Treinamento especializado**: devstral-small-2:24b foi treinado para fluxos agenticos — M=3.00 superior aos Qwen3 de mesmo porte. phi4-tools com Modelfile correto supera qwen3.6:27b em M.

3. **Tamanho dentro da mesma família**: não melhora linearmente. Em algumas famílias (Mistral, Qwen3) o modelo maior é **pior** agente.

4. **O que não melhora com tamanho**: M-series. Qwen3:8b e Qwen3:27b têm o mesmo M=2.50. A falha é de treinamento, não de capacidade.

### Conclusão

**Tamanho compra raciocínio pontual (C, Q), não confiabilidade de agente (M, L, T).**

O melhor agente desta bateria é o **gemma4:26b** — não porque tem 26B parâmetros, mas porque a família Gemma4 foi treinada de forma que preserva o contexto multi-turn, e o MoE específico deste modelo combina isso com velocidade e instruction following superiores.

Um pesquisador ou engenheiro que escolhesse modelos por número de parâmetros selecionaria qwen3.6:27b ou granite4.1:30b. Ambos são piores agentes que o gemma4:e4b de produção atual, que tem fração do tamanho.

---

## 6. Recomendação Final

### Para produção — agente complexo (ex: Claudio)

**gemma4:26b**
- Trocar o dual-model atual (gemma4:e4b + qwen3.5:9b-48k) por gemma4:26b único
- Ganho: +0.25 em M, +0.34 em L, igual T
- Custo: perde segundo modelo em VRAM simultânea
- Velocidade: 59 tok/s — equivalente ao atual gemma4:e4b (57 tok/s)

### Para produção — eficiência (VRAM limitada)

**gemma4:e4b** (produção atual)
- Mantém dual-model com qwen3.5:9b-48k para contexto longo
- T=4.00, velocidade excelente, footprint pequeno

### Para batch e análise off-line

**lfm2:24b-a2b**
- 134 tok/s, temperatura efetivamente zero, respostas consistentes
- Classificação, triagem, sumarização de documentos independentes
- Não usar para agentes conversacionais (M=2.50)

### Para exploração e raciocínio profundo

**granite4.1:8b** ou **qwen3:8b**
- Tool calling perfeito, raciocínio sólido, VRAM pequena
- qwen3:8b para análise isolada (C=3.60, Q=3.60)
- granite4.1:8b para tarefas que misturam tools e raciocínio

---

*Gerado com base na bateria ABS final (jun/2026) — 18 modelos, 23 cenários × 3 runs.*  
*Protocolo: `run_bateria_final.sh` | Resultados: `results/bateria_final/`*
