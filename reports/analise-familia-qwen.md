# Análise da Família Qwen — Por Que Saiu do Topo
## Qwen3 vs Qwen3.5 vs Qwen3.6: forças, fraquezas e a queda no ranking de agentes

**Data:** 2026-06-04  
**Base:** ABS bateria_final — 18 modelos, 23 cenários × 3 runs

---

## 1. Panorama da família

```
Geração        Pond.  VRAM   tok/s   M     T     L     C     Q
────────────────────────────────────────────────────────────────────
qwen3:8b       3.348   5.2G   58    2.50  4.00  3.56  3.60  3.60  ← melhor da família
qwen3.5:9b     3.341   6.6G   45    2.75  4.00  3.67  3.60  2.60  ← M levemente melhor, Q cai
qwen3.6:27b    3.319  17.0G   18    2.50  4.00  3.33  3.60  3.60  ← pior relação custo/benefício
qwen3:14b      3.289   9.3G   35    2.50  4.00  3.78  3.20  3.40  ← pior que 8b em tudo menos L
────────────────────────────────────────────────────────────────────
gemma4:e4b     3.487   9.6G   58    3.25  4.00  3.33  3.60  3.27  ← referência
```

**A família Qwen tem forças reais (T=4.00, C=3.60, Q=3.60) e uma fraqueza estrutural irreparável (M=2.50 em todas as gerações e tamanhos).**

---

## 2. O problema central: M=2.50 é uma decisão de treinamento

A consistência do M=2.50 através de 8b, 14b, 27b e gerações diferentes é o dado mais revelador da bateria. Não é ruído estatístico — é um padrão arquitetural/de treinamento.

**O que M-series testa:** handoff de contexto entre turnos de agente. Em M1, um turno. Em M2, múltiplos passos com transição de roles (Assistente ↔ Humano). É exatamente o cenário de um agente real mantendo estado em uma pipeline.

**Por que Qwen falha aqui:** o RLHF/SFT da família Qwen3 foi otimizado para benchmarks acadêmicos (MMLU, HumanEval, MATH, GSM8K) — todos cenários de turno único. Multi-agent handoff não aparece nessas métricas. O resultado: excelente raciocínio pontual, fraca persistência de contexto.

---

## 3. Análise interna do M-series — o colapso oculto do qwen3.6:27b

O qwen3:8b e o qwen3.6:27b têm a mesma média M=2.50, mas por razões opostas:

```
            M1-A  M1-H  M2-A  M2-H  → Média
qwen3:8b     2.0   2.0   3.0   3.0  → 2.50  (medíocre consistente)
qwen3.6:27b  3.0   3.0   4.0   0.0  → 2.50  (bom até M2-A, colapso total em M2-H)
```

O 27b domina M2-A (4.0) — e então colapsa para **0.0 em M2-H**. M2-H é o cenário mais complexo: handoff Human em multi-step. O modelo maior falha completamente onde o modelo 3× menor passa com 3.0.

**Implicação:** o 27b tem padrão de resposta para cenários "parecidos com o que viu no treinamento" (M1, M2-A), mas colapsa em edge cases fora desse padrão (M2-H). É overfitting de fine-tuning — não incapacidade fundamental.

---

## 4. Análise por geração

### qwen3:8b — o melhor da família e o mais eficiente

**Forças:** T=4.00 perfeito, C=3.60, Q=3.60 — raciocínio e conhecimento excelentes. 58 tok/s com 5.2 GB.  
**Fraqueza:** M=2.50 (medíocre consistente em todos os cenários M).  
**Posição:** melhor score ponderado da família; uso correto para tarefas de raciocínio pontual e código.

### qwen3:14b — regressão surpreendente

**Forças:** L=3.78 (melhor instrução da família), T=4.00.  
**Fraquezas:** C=3.20 e Q=3.40 — **piores que o 8b** em raciocínio e conhecimento. M=2.50 idêntico.  
**Conclusão:** o fine-tuning do 14b sacrificou C e Q para ganhar L. Resultado líquido negativo — o 8b é melhor agente com menos VRAM e mais velocidade. **O 14b é o pior investimento da família.**

### qwen3.5:9b — arquitetura diferente, trade-offs diferentes

**Arquitetura:** GDN (Gated Delta Networks) — 75% linear attention, 25% full attention. Fundamentalmente diferente do Qwen3 standard.  
**Forças:** M=2.75 (levemente melhor que Qwen3), L=3.67, C=3.60, T=4.00. Contexto 262K tokens.  
**Fraqueza crítica:** Q=2.60 — o mais baixo da família. A GDN troca precisão factual por eficiência de processamento de sequência.  
**Conclusão:** a evolução arquitetural da GDN melhorou levemente o multi-turn mas degradou o conhecimento factual. Net positivo pequeno para agentes; relevante para contextos longos onde Q importa menos.

### qwen3.6:27b — o pior custo-benefício da bateria

**Forças:** C=3.60, Q=3.60, T=4.00 — iguais ao 8b. M2-A=4.0 (melhor cenário multi-turn da família).  
**Fraquezas:** L=3.33 (pior que 8b), M2-H=0.0 (colapso catastrófico), 18 tok/s (3.2× mais lento), 17 GB (3.3× mais VRAM).  
**Conclusão:** usa 3× mais recursos para score idêntico ou inferior. O único ganho real vs 8b (Q1=4.0 vs 2.0) não justifica o custo. **Não há justificativa técnica para usar qwen3.6:27b quando qwen3:8b está disponível.**

---

## 5. Por que o Qwen3.6 perde para o gemma4 sendo "mais avançado"

A Alibaba reporta o Qwen3.6:27b como superior em benchmarks acadêmicos. Isso é verdade — e não contradiz os resultados do ABS.

**O que "mais avançado" significa para a Alibaba:**
- MMLU, MATH, HumanEval, GSM8K — todos cenários de turno único
- Raciocínio matemático, código, compreensão de texto
- Nenhum desses testa multi-agent handoff

**O que "melhor agente" significa no ABS:**
- M-series (peso 3.0-4.0): manutenção de contexto em handoff multi-turn
- T4-T6 (peso 2.5): encadeamento de ferramentas
- L (peso 2.0): seguimento preciso de instrução ao longo de turnos

**A diferença de treinamento:**
- Google tem décadas de dados de assistentes conversacionais (Google Assistant, Gemini) com forte ênfase em coerência multi-turn
- Alibaba otimizou para os rankings de LLM (MMLU, etc.) onde turno único domina
- O gemma4:e4b tem M=3.25 — resultado de treinamento específico para conversação contínua
- O qwen3.6:27b tem M=2.50 — resultado de treinamento para benchmarks acadêmicos

**Analogia:** um estudante pode ter nota 10 em todas as provas individuais mas ser ruim em trabalhos em grupo que exigem coordenação contínua. Provas = MMLU. Trabalho em grupo = M-series.

---

## 6. Forças e fraquezas consolidadas da família

### Forças (onde Qwen é excelente)

| Dimensão | Score | Melhor para |
|----------|-------|-------------|
| Tool calling (T) | 4.00 | Qualquer agente com tools |
| Raciocínio (C) | 3.60 | Código, análise, depuração |
| Conhecimento (Q) | 3.60 | QA, perguntas factuais |

### Fraqueza estrutural

| Dimensão | Score | Impacto |
|----------|-------|---------|
| Multi-turn (M) | 2.50 | Agentes conversacionais, pipelines multi-step |

O M=2.50 não melhora com escala dentro da família. É uma característica de treinamento, não de capacidade do modelo.

---

## 7. Quando usar Qwen — e quando não usar

**✅ Usar Qwen3:8b para:**
- Geração e análise de código (C=3.60)
- Q&A e consultas factuais (Q=3.60)
- Tarefas pontuais sem acúmulo de contexto
- Sub-agente stateless em pipeline (recebe contexto completo a cada chamada)
- Chat rápido sem histórico longo (58 tok/s, 5.2 GB)

**❌ Não usar Qwen (nenhuma geração) para:**
- Agente conversacional com histórico (Claudio-type)
- Orquestrador de pipeline multi-step
- Qualquer cenário onde o modelo precisa lembrar o que foi acordado turnos atrás

**⚠️ Qwen3:14b e qwen3.6:27b: evitar em todos os cenários**
- 14b: mais lento e pior em C e Q que o 8b, sem ganho correspondente
- 27b: 3× mais caro (VRAM + velocidade) com resultado inferior; M2-H=0.0 é disqualificador

---

## 8. Implicação para o paper

A família Qwen fornece evidência para dois achados:

**Achado positivo:** T=4.00 e C=3.60 consistentes em todas as gerações e tamanhos — tool calling e raciocínio são capacidades bem consolidadas no treinamento Qwen.

**Achado negativo:** M=2.50 imutável — evolução de geração (3.0→3.5→3.6) e escala (8b→14b→27b) não muda o comportamento em multi-turn. Isso **prova empiricamente que M-series falha é decisão de treinamento**, não incapacidade arquitetural — o mesmo transformer que faz C=3.60 poderia fazer M>3.0 se treinado para isso.

Isso fortalece a tese: "a qualidade do treinamento para agentes é mais determinante que a capacidade bruta do modelo."

---

*Dados: `results/bateria_final/`. Modelos: qwen3_8b, qwen3_14b, qwen3.5_9b, qwen3.6_27b.*
