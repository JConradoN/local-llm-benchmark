# Experimento: Thinking Mode (CoT) na Família Qwen
## Impacto do Chain-of-Thought no Desempenho Agentico

**Data:** 2026-06-04  
**Protocolo:** ABS 23 cenários × 3 runs, num_ctx=4096, think=true via Ollama API  
**Modelos testados:** qwen3:8b, qwen3:14b, qwen3.5:9b, qwen3.6:27b  
**Base:** bateria_final jun/2026 (mesmo protocolo, think=false)

---

## 1. Motivação

A família Qwen apresenta M-series consistentemente abaixo de gemma4 no ABS. A hipótese de pesquisa:

> **H_think:** O thinking mode (CoT ativo) pode melhorar o M-series do Qwen, corrigindo via inferência o que o treinamento não consolidou.

Se M melhorar com thinking → limitação de inferência (corrigível).  
Se M permanecer igual ou piorar → limitação de treinamento (estrutural).

---

## 2. Resultados por modelo

### qwen3:8b

| Série | Base | Think | Δ |
|-------|------|-------|---|
| T | 4.00 | 3.45 | -0.55 |
| C | 3.50 | 2.90 | -0.60 |
| Q | 3.37 | 2.53 | -0.84 |
| L | 3.22 | 2.83 | -0.39 |
| M | 3.00 | 2.54 | **-0.46** |
| **Global** | **3.478** | **2.891** | **-0.587** |

M-series detalhe:
```
M1-A: 3.00 → 2.50  (-0.50)   M1-H: 3.00 → 2.50  (-0.50)
M2-A: 3.00 → 2.67  (-0.33)   M2-H: 3.00 → 2.50  (-0.50)
```
**Conclusão:** thinking degrada M (latência do CoT penaliza LAT). H_think rejeitada para 8b.

---

### qwen3:14b

| Série | Base | Think | Δ |
|-------|------|-------|---|
| T | 3.83 | 3.11 | **-0.72** |
| C | 3.20 | 2.64 | -0.56 |
| Q | 3.00 | 2.44 | -0.56 |
| L | 3.11 | 2.67 | -0.44 |
| M | 2.50 | 2.29 | -0.21 |
| **Global** | **3.188** | **2.664** | **-0.524** |

M-series detalhe:
```
M1-A: 2.50 → 2.00  (-0.50)   M1-H: 2.50 → 2.00  (-0.50)
M2-A: 2.50 → 2.50  (0.00)    M2-H: 2.50 → 2.50  (0.00)
```
**Destaque negativo:** T-series colapsa -0.72 — o maior T-degradation de todos os modelos. O 14b overthinka tool calls que deveriam ser diretos, adicionando latência sem ganho qualitativo. H_think rejeitada para 14b.

---

### qwen3.5:9b ⭐ Caso especial

| Série | Base | Think | Δ |
|-------|------|-------|---|
| T | 3.80 | 3.58 | -0.22 |
| C | 3.40 | 3.20 | -0.20 |
| Q | 2.60 | 1.50 | **-1.10** |
| L | 3.22 | 2.17 | **-1.05** |
| M | 2.62 | 3.00 | **+0.38** ↑ |
| **Global** | **3.174** | **2.761** | **-0.413** |

M-series detalhe:
```
M1-A: 3.00 → 3.00  (0.00)    M1-H: 2.50 → 3.00  (+0.50)
M2-A: 2.50 → 3.00  (+0.50)   M2-H: 2.50 → 3.00  (+0.50)
```
**Conclusão:** qwen3.5 é o **único modelo onde M melhora com thinking** (+0.38). A arquitetura GDN (75% linear attention + 25% full attention) com fine-tuning agentico parece usar o espaço de CoT para raciocinar sobre handoff de contexto.

O custo: Q-series e L-series colapsam por latência (-1.10 e -1.05). Q2 vai de 2.00 para 0.00 — o CoT gera centenas de tokens de raciocínio antes de responder, e Q2 penaliza fortemente latência.

**H_think parcialmente confirmada para qwen3.5:** CoT melhora M, mas o custo é inaceitável para produção.

---

### qwen3.6:27b

| Série | Base | Think | Δ |
|-------|------|-------|---|
| T | 3.17 | 3.17 | 0.00 |
| C | 2.77 | 2.50 | -0.27 |
| Q | 2.70 | 1.60 | **-1.10** |
| L | 2.67 | 2.17 | -0.50 |
| M | 2.25 | 2.00 | -0.25 |
| **Global** | **2.753** | **2.348** | **-0.406** |

M-series detalhe:
```
M1-A: 2.50 → 2.00  (-0.50)   M1-H: 2.50 → 1.50  (-1.00)
M2-A: 2.50 → 2.00  (-0.50)   M2-H: 1.50 → 2.50  (+1.00)
```
**Conclusão:** M2-H melhora (+1.00) mas M1-H colapsa (-1.00). Resultado líquido negativo. T-series neutro é o único destaque positivo — mas não justifica o custo global. H_think rejeitada para 27b.

---

## 3. Quadro comparativo final

```
Modelo         Base   Think  Δ Global  M-base  M-think  ΔM
──────────────────────────────────────────────────────────────
qwen3:8b       3.478  2.891   -0.587   3.00    2.54    -0.46
qwen3:14b      3.188  2.664   -0.524   2.50    2.29    -0.21
qwen3.5:9b     3.174  2.761   -0.413   2.62    3.00    +0.38 ★
qwen3.6:27b    2.753  2.348   -0.406   2.25    2.00    -0.25
──────────────────────────────────────────────────────────────
```

**Degradação consistente em Q-series** (latência):
- qwen3:8b: -0.84
- qwen3:14b: -0.56
- qwen3.5:9b: -1.10
- qwen3.6:27b: -1.10

---

## 4. Análise dos mecanismos

### Por que Q e L colapsam em todos os modelos

Q-series e L-series incluem LAT como critério de avaliação. Thinking mode gera tokens de raciocínio (50-500+ tokens) antes da resposta final. Com num_ctx=4096 fixo:

- qwen3:8b a 50 tok/s: +200 tokens CoT = +4s de latência
- qwen3.5:9b a 45 tok/s: +400 tokens CoT = +9s de latência
- qwen3.6:27b a 18 tok/s: +300 tokens CoT = +17s de latência

Q2 (que exige resposta rápida) vai a 0.00 em 3 dos 4 modelos. O cenário testa se o modelo responde dentro de uma janela de tempo — CoT inviabiliza isso estruturalmente.

### Por que qwen3.5 é diferente no M-series

qwen3.5 usa arquitetura GDN (Gated Delta Networks) com 75% de linear attention. A hipótese é que:
1. O fine-tuning agentico do qwen3.5 foi treinado com exemplos de raciocínio sobre handoff de contexto
2. A GDN tem menor overhead por token no processamento de sequências longas
3. O CoT ativa caminhos de raciocínio que o treinamento preparou para contexto multi-turn

Isso explica por que 8b (transformer padrão) e 27b (transformer padrão maior) não se beneficiam: a arquitetura e o treinamento não foram configurados para usar CoT em handoff de contexto.

### Por que qwen3:14b tem o pior T-degradation

O 14b foi fine-tuned com ênfase em L (instrução), sacrificando C e Q (achado da bateria_final). Com thinking ativo, o modelo aplica o mesmo mecanismo de raciocínio cuidadoso para tool calls, que são tarefas onde velocidade e precisão de execução importam mais que deliberação. Resultado: overthinkin mata T-series (-0.72), a maior degradação T entre todos os modelos.

---

## 5. Conclusões

### H_think: resultado

| Modelo | H_think para M | Resultado geral |
|--------|---------------|-----------------|
| qwen3:8b | ❌ Rejeitada | M piora -0.46 |
| qwen3:14b | ❌ Rejeitada | M piora -0.21 |
| qwen3.5:9b | ⚠️ Parcial | M melhora +0.38, global piora -0.413 |
| qwen3.6:27b | ❌ Rejeitada | M piora -0.25 |

### Implicações para a tese

1. **Thinking mode é contraindicado para agentes em produção.** Todos os modelos pioram no score global. Latência real em produção seria ainda maior que no ABS (cenários ABS são curtos).

2. **A limitação M do Qwen3 genérico é de treinamento, não de inferência.** qwen3:8b e 14b não melhoram M mesmo com CoT explícito. Prompt engineering não corrige o que o RLHF não consolidou.

3. **qwen3.5 abre uma exceção metodológica importante.** O CoT melhora M no modelo com arquitetura e fine-tuning agentico. Isso indica que a limitação M do Qwen3 genérico é recuperável com o treinamento certo — não é uma limitação arquitetural fundamental.

4. **Thinking mode tem caso de uso válido: análise offline.** Cenários sem restrição de latência (análise de código longa, revisão de documentos, raciocínio matemático) podem se beneficiar do CoT. O problema é específico a agentes onde LAT é critério.

### Para o paper

O experimento thinking fornece evidência adicional para o Achado 1 (treinamento prediz M-series):
- Modelos genéricos: CoT não corrige falha de treinamento
- Modelo com fine-tuning agentico (qwen3.5): CoT abre parcialmente o M-series
- Isso **prova que M-series é sensível ao treinamento**, não à arquitetura transformer em si

Sugestão de seção: *"Chain-of-Thought como Sonda de Treinamento: Evidência de que M-series Falhas São Recuperáveis com Fine-tuning Agentico"*

---

## 6. Dados

```
results/qwen_thinking/qwen3_8b_think/    — 23 cenários × 3 runs
results/qwen_thinking/qwen3_14b_think/   — 23 cenários × 3 runs
results/qwen_thinking/qwen3_5_9b_think/  — 23 cenários × 3 runs
results/qwen_thinking/qwen3_6_27b_think/ — 23 cenários × 3 runs
```

*Baseline: `results/bateria_final/` (jun/2026, 18 modelos)*
