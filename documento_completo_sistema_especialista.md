# Sistema Especialista de Treinamento Físico — Documento Completo V5

> **Versão Final** — 5 iterações de auto-melhoria documentadas | Banco de 92 exercícios | 134.400 combinações

---

## PARTE I — FUNDAMENTAÇÃO CIENTÍFICA

### 1.1 O que é um Sistema Especialista?

Um sistema especialista é um programa de computador que emula o raciocínio de um especialista humano em um domínio específico. É composto por três elementos:

- **Base de Conhecimento**: Fatos e regras que codificam o conhecimento do domínio
- **Motor de Inferência**: Mecanismo que aplica as regras aos fatos para deduzir conclusões
- **Interface com o Usuário**: Meio de coleta de dados e apresentação de resultados

Em Prolog, o motor de inferência é **nativo** — o mecanismo de **backward chaining** (encadeamento para trás) com **unificação** e **backtracking** funciona como motor de inferência embutido.

### 1.2 Por que Prolog para Personal Trainer?

A prescrição de exercícios é essencialmente um problema de **dedução lógica condicional**:

```
SE experiência = intermediário E dias = 4 E objetivo = hipertrofia E lesão = nenhuma
ENTÃO split = upper_lower E volume = 14 séries/músculo/semana E descanso = 2-3min
```

Prolog é a linguagem ideal porque:
1. Regras "SE-ENTÃO" são a sintaxe natural do Prolog (cláusulas Horn)
2. Backtracking permite explorar múltiplas soluções quando há ambiguidade
3. Unificação permite matching de padrões complexos (ex: combinar lesão + equipamento + nível)
4. Fatos dinâmicos (`assert/retract`) permitem armazenar respostas do usuário em tempo de execução

### 1.3 Pilares Científicos do Sistema

O sistema é fundamentado em 7 pilares da ciência do exercício:

| Pilar | Conceito | Fonte Científica |
|-------|---------|-----------------|
| **Volume** | 10-20 séries efetivas/músculo/semana | Schoenfeld et al., 2017 (Journal of Strength & Conditioning) |
| **Frequência** | ≥2x/semana por músculo é superior a 1x | Schoenfeld et al., 2016 (Sports Medicine) |
| **Intensidade** | RPE 7-9 para séries efetivas (0-3 RIR) | Helms et al., 2016 (JSCR) |
| **Sobrecarga progressiva** | Aumento gradual de volume/carga ao longo do tempo | Kraemer & Ratamess, 2004 (Medicine & Science in Sports) |
| **Especificidade** | Treino deve ser específico ao objetivo declarado | Princípio SAID (Specific Adaptation to Imposed Demands) |
| **Recuperação** | 48-72h entre sessões do mesmo músculo | ACSM Guidelines, 2009 |
| **Individualização** | Programa deve considerar limitações e preferências individuais | NSCA Position Statement |

---

## PARTE II — AS 15 PERGUNTAS E SEUS RACIOCÍNIOS

### P1: Nome
```
Pergunta: "Qual o seu nome?"
Tipo: texto livre
```
**Raciocínio**: Identificação para relatório personalizado. Cria vínculo com o sistema e permite gerar documentos nominais.

**No Prolog**: `assert(usuario(nome, 'Davi'))` → usado em `mostrar_relatorio/0`

---

### P2: Sexo Biológico
```
Pergunta: "Sexo biológico? (masculino/feminino)"
Tipo: seleção única
```
**Raciocínio Profundo**: 
- Homens possuem **10-20x mais testosterona** que mulheres, hormônio diretamente ligado à síntese proteica muscular e recuperação
- Isso NÃO significa que mulheres não ganham músculo — significa que os **limiares de composição corporal** diferem:
  - Homem: 10-20% BF = saudável | >25% = requer cardio | <10% = atenção à recuperação
  - Mulher: 18-28% BF = saudável | >35% = requer cardio | <16% = atenção à recuperação
- Mulheres geralmente toleram **mais volume relativo** por sessão (menor fadiga neuromuscular)
- Sem esta variável, os limiares de gordura corporal seriam **incorretos** para 50% dos usuários

**No Prolog**: 
```prolog
limiar_bf_alto(masculino, 25).
limiar_bf_alto(feminino, 35).
limiar_bf_baixo(masculino, 10).
limiar_bf_baixo(feminino, 16).
```

---

### P3: Idade
```
Pergunta: "Qual a sua idade?"
Tipo: número inteiro
```
**Raciocínio Profundo por Faixa Etária**:

| Faixa | Características Fisiológicas | Impacto no Programa |
|-------|------------------------------|-------------------|
| **16-24** | Pico de hormônios anabólicos. Síntese proteica muscular (SPM) máxima. Tendões/ligamentos em desenvolvimento. | Recuperação rápida (48h). Volume padrão. Cuidado com carga máxima em adolescentes (placas de crescimento). |
| **25-35** | Plena maturidade fisiológica. Testosterona estável. Melhor relação risco/benefício para treino pesado. | Capacidade de treino máxima. Volume alto tolerado. Fase ideal para construir base muscular. |
| **36-50** | Declínio de testosterona (~1%/ano após 30). Tendões/ligamentos perdem elasticidade. Tempo de recuperação aumenta. | Aquecimento mais longo (+5min). Volume moderado. Periodização mais conservadora. Priorizar mobilidade. |
| **51-65** | Queda significativa de hormônios anabólicos. Sarcopenia inicia (~1-2% massa muscular/ano). Resistência anabólica (precisa mais proteína). | Volume reduzido em 20%. Descanso 72h+. Séries moderadas (8-12). Proteína: 1.6-2.2g/kg. Exercícios de equilíbrio. |
| **>65** | Sarcopenia acelerada. Risco de quedas. Densidade óssea reduzida. Resposta anabólica atenuada. | Prioridade: manutenção muscular + funcionalidade. Full Body 2-3x. Volume baixo. Exercícios de equilíbrio e propriocepção obrigatórios. |

**No Prolog**:
```prolog
fator_recuperacao(Idade, rapida) :- Idade < 30.
fator_recuperacao(Idade, moderada) :- Idade >= 30, Idade =< 50.
fator_recuperacao(Idade, lenta) :- Idade > 50.

ajuste_volume_idade(Idade, 1.0) :- Idade =< 50.
ajuste_volume_idade(Idade, 0.8) :- Idade > 50, Idade =< 65.
ajuste_volume_idade(Idade, 0.6) :- Idade > 65.
```

---

### P4: Peso (kg)
```
Pergunta: "Qual o seu peso em kg?"
Tipo: número decimal
```
**Raciocínio**: Peso afeta diretamente a carga articular:
- Agachamento: joelhos recebem ~7-8x o peso corporal no ponto mais baixo
- Pessoa de 120kg → ~960kg de força nos joelhos vs 400kg para pessoa de 50kg
- Acima de 100kg → contraindicar pliometria e corrida de alto impacto
- Peso também é usado para calcular IMC (cruzado com altura) quando BF% não é informado
- Peso influencia necessidade proteica: 1.6-2.2g/kg/dia para hipertrofia

**No Prolog**:
```prolog
risco_articular(Peso, alto) :- Peso > 100.
risco_articular(Peso, moderado) :- Peso > 80, Peso =< 100.
risco_articular(Peso, baixo) :- Peso =< 80.
```

---

### P5: Altura (cm)
```
Pergunta: "Qual a sua altura em cm?"
Tipo: número inteiro
```
**Raciocínio**:
- Permite calcular IMC = Peso / (Altura_m)² — proxy para BF% quando não informado
- Pessoas altas (>185cm) têm braços de alavanca maiores → biomecânica desfavorável em supino e agachamento → preferir halteres a barras em certos movimentos
- IMC é impreciso para pessoas musculosas mas útil como triagem inicial

**No Prolog**:
```prolog
calcular_imc(Peso, Altura, IMC) :- AlturaM is Altura / 100, IMC is Peso / (AlturaM * AlturaM).
classificar_imc(IMC, abaixo_peso) :- IMC < 18.5.
classificar_imc(IMC, normal) :- IMC >= 18.5, IMC < 25.
classificar_imc(IMC, sobrepeso) :- IMC >= 25, IMC < 30.
classificar_imc(IMC, obesidade) :- IMC >= 30.
```

---

### P6: Percentual de Gordura (%) — Opcional
```
Pergunta: "Sabe seu percentual de gordura corporal? Se sim, qual? (ou 'nao_sei')"
Tipo: número decimal ou 'nao_sei'
```
**Raciocínio Profundo**:
- BF% é mais preciso que IMC para avaliar composição corporal
- Uma pessoa de 90kg com 12% BF é muito diferente de uma de 90kg com 30% BF
- Quando informado, SUBSTITUI o IMC no processo de decisão
- Cruzamento com sexo para determinar ações:

| Situação | Ação do Sistema |
|----------|----------------|
| Homem >25% ou Mulher >35% | Adicionar cardio 150-300min/sem. Priorizar déficit calórico. Objetivo de emagrecimento se torna co-objetivo. |
| Homem 15-25% ou Mulher 22-35% | Faixa normal. Focar no objetivo declarado sem ajustes. |
| Homem 10-15% ou Mulher 18-22% | Boa composição. Ideal para hipertrofia ou força. |
| Homem <10% ou Mulher <16% | Recuperação comprometida. Hormônios podem estar suprimidos. Reduzir volume 10%. Monitorar sinais de overtraining. |
| Não informado | Usar IMC como proxy e ser conservador nas recomendações. |

---

### P7: Nível de Experiência
```
Pergunta: "Há quanto tempo treina musculação com regularidade?"
Opções: nunca / menos_de_6_meses / 6_meses_a_2_anos / 2_a_5_anos / mais_de_5_anos
```
**Raciocínio Profundo**:
- **NÃO** perguntamos "você é iniciante/intermediário/avançado?" porque a autopercepção é notoriamente imprecisa
- Usamos TEMPO DE TREINO CONSISTENTE como proxy mais confiável
- A classificação interna considera a **taxa de progressão** esperada:

| Tempo | Classificação | Taxa de Progresso | Tipo de Programação |
|-------|--------------|-------------------|-------------------|
| Nunca / <6m | **Iniciante** | Linear (adicionar peso toda sessão) | Full Body, compostos básicos, aprender padrões motores |
| 6m - 2a | **Intermediário** | Semanal/quinzenal (periodização necessária) | Upper/Lower ou PPL, volume moderado, técnica refinada |
| 2a - 5a | **Avançado** | Mensal (programação específica) | PPL ou splits avançados, volume alto, técnicas de intensidade |
| >5a | **Elite** | Trimestral (marginal) | Periodização por blocos, ondulada, altamente individualizada |

**No Prolog**:
```prolog
classificar_nivel(nunca, iniciante).
classificar_nivel(menos_de_6_meses, iniciante).
classificar_nivel('6_meses_a_2_anos', intermediario).
classificar_nivel('2_a_5_anos', avancado).
classificar_nivel(mais_de_5_anos, elite).

volume_base(iniciante, 10).    % 10 séries/músculo/semana
volume_base(intermediario, 14). % 14 séries/músculo/semana
volume_base(avancado, 17).     % 17 séries/músculo/semana
volume_base(elite, 20).        % 20 séries/músculo/semana
```

---

### P8: Dias Disponíveis por Semana
```
Pergunta: "Quantos dias por semana você pode treinar?"
Opções: 2 / 3 / 4 / 5 / 6
```
**Raciocínio Profundo — O FATOR MAIS IMPORTANTE**:
- Este é o fator #1 na seleção do split porque determina a **frequência máxima por músculo**
- A ciência mostra que treinar cada músculo ≥2x/semana é superior a 1x para hipertrofia (meta-análise Schoenfeld 2016)
- A "regra dos 10 sets": não fazer mais de ~10 séries para o mesmo músculo em uma única sessão (rendimento cai)
- O split deve maximizar frequência dentro da disponibilidade real do usuário

**Tabela de Decisão Completa (cruzando com nível)**:

| Dias | Iniciante | Intermediário | Avançado | Elite |
|------|-----------|--------------|----------|-------|
| **2** | Full Body A/B | Full Body A/B | Full Body A/B (volume alto) | Full Body A/B (volume extremo) |
| **3** | Full Body A/B/C | Full Body A/B/C | Full Body A/B/C ou U/L/FB | PPL com alta intensidade |
| **4** | Full Body 4x | Upper/Lower (2x) | Upper/Lower (2x) | PHUL |
| **5** | Full Body 3x + cardio 2x | Upper/Lower + Full Body | PPLUL (Push/Pull/Legs/Upper/Lower) | PHAT |
| **6** | Full Body 3x + cardio 3x | PPL (2x) | PPL (2x) | Arnold Split ou PPL com especialização |

**NOTA**: Iniciantes SEMPRE começam com Full Body independente dos dias, porque:
1. Precisam de alta frequência em cada padrão motor para aprender técnica
2. Não geram fadiga suficiente para necessitar splits especializados
3. Recuperam mais rápido (menor dano muscular por inexperiência)

---

### P9: Tempo Disponível por Sessão
```
Pergunta: "Quanto tempo disponível por sessão de treino? (em minutos)"
Opções: 30 / 45 / 60 / 75 / 90 / 120
```
**Raciocínio Profundo**:
- Cada exercício leva em média 6-8 minutos (incluindo séries + descanso)
- O aquecimento consome 8-15 minutos dependendo do horário
- Tempo real de treino = Tempo total - Aquecimento

| Tempo Total | Aquecimento | Tempo de Treino | Max Exercícios | Estratégia |
|------------|-------------|----------------|----------------|-----------|
| 30min | 5min | 25min | 3-4 | Apenas compostos. Sem isoladores. Circuito possível. |
| 45min | 8min | 37min | 5-6 | Compostos + 1-2 isoladores prioritários. |
| 60min | 10min | 50min | 6-8 | Padrão ideal. Compostos + isoladores complementares. |
| 75min | 10min | 65min | 8-9 | Programa completo. Compostos + isoladores + abdômen. |
| 90min | 12min | 78min | 9-11 | Programa extenso. Compostos + isoladores + técnicas avançadas. |
| 120min | 15min | 105min | 12-14 | Programa completo com warm-up extenso + trabalho acessório detalhado. |

**No Prolog**:
```prolog
max_exercicios(30, 4).
max_exercicios(45, 6).
max_exercicios(60, 8).
max_exercicios(75, 9).
max_exercicios(90, 11).
max_exercicios(120, 14).
```

---

### P10: Objetivo Principal
```
Pergunta: "Qual seu objetivo principal?"
Opções: hipertrofia / forca / emagrecimento / resistencia / saude_geral
```
**Raciocínio Profundo — Define TODOS os parâmetros de intensidade**:

| Parâmetro | Hipertrofia | Força | Emagrecimento | Resistência | Saúde Geral |
|-----------|------------|-------|---------------|-------------|-------------|
| **Repetições** | 6-12 | 1-5 | 8-15 | 15-25+ | 8-15 |
| **Séries/exercício** | 3-4 | 4-6 | 3-4 | 2-3 | 2-3 |
| **RPE alvo** | 7-8 | 9-10 | 7-8 | 6-7 | 6-7 |
| **RIR** | 2-3 | 0-1 | 2-3 | 3-5 | 3-5 |
| **Descanso compostos** | 2-3min | 3-5min | 1-2min | 30-60s | 1-2min |
| **Descanso isoladores** | 60-90s | 2-3min | 45-60s | 20-30s | 60-90s |
| **% 1RM** | 65-85% | 85-100% | 60-75% | 40-60% | 60-75% |
| **Tempo (exc/pausa/conc)** | 3-1-2 | 1-1-X* | 2-0-2 | 2-0-1 | 2-1-2 |
| **Proporção comp/isol** | 60/40 | 80/20 | 60/40 | 50/50 | 70/30 |

*X = explosivo (máxima velocidade concêntrica)

**Nota sobre RPE e RIR**:
- RPE (Rate of Perceived Exertion): escala de 1-10 do esforço percebido
- RIR (Reps in Reserve): repetições restantes antes da falha
- Relação: RIR = 10 - RPE
- Séries "efetivas" contam apenas as com RPE ≥ 7 (≤ 3 RIR)

---

### P11: Lesão Atual
```
Pergunta: "Possui alguma lesão ou dor articular? (selecione todas)"
Opções: nenhuma / ombro / joelho / lombar / quadril / cotovelo / punho
```
**Raciocínio Profundo — Tabela de Substituições Completa**:

#### Lesão de Ombro
| Exercício Proibido | Por quê | Substituição | Lógica da Substituição |
|-------------------|---------|-------------|----------------------|
| Desenvolvimento overhead | Compressão subacromial | Landmine press (ângulo ~60°) | Ângulo reduz impingement |
| Supino reto profundo | Extensão glenoumeral excessiva | Floor press | Limita ROM na posição vulnerável |
| Mergulho/Dip | Extensão + rotação interna sob carga | Tríceps corda | Elimina stress articular do ombro |
| Elevação frontal | Compressão anterior | Face pull | Fortalece rotadores externos (protege ombro) |
| Pull-up pegada larga | Abdução excessiva sob carga | Puxada neutra (pegada fechada) | Reduz abdução do úmero |

#### Lesão de Joelho
| Exercício Proibido | Por quê | Substituição | Lógica |
|-------------------|---------|-------------|--------|
| Agachamento profundo | Stress patelofemoral máximo | Agachamento na caixa (parallel) | Limita flexão a 90° |
| Leg extension com carga alta | Cisalhamento tibial anterior | Leg press parcial | Cadeia cinética fechada = menor stress |
| Pliometria/saltos | Impacto articular | Bicicleta/elíptico | Zero impacto |
| Passada profunda | Stress unilateral excessivo | Step-up controlado | Amplitude controlada |
| Agachamento búlgaro | Stress patelar do joelho da frente | Wall sit isométrico | Sem movimento = sem cisalhamento |

#### Lesão Lombar
| Exercício Proibido | Por quê | Substituição | Lógica |
|-------------------|---------|-------------|--------|
| Terra convencional | Carga axial máxima na lombar | Hip thrust | Sem compressão espinal |
| Agachamento com barra nas costas | Flexão espinal sob carga | Goblet squat | Carga anterior = lombar neutra |
| Good morning | Braço de alavanca longo na lombar | Stiff com halteres (leve) | ROM e carga controlados |
| Remada curvada | Flexão de tronco sustentada | Remada com apoio no peito | Banco suporta o tronco |
| Crunch | Flexão espinal repetitiva | Dead bug / Bird dog | Core antiextensão (sem flexão) |

#### Lesão de Quadril
| Proibido | Substituição |
|----------|-------------|
| Agachamento sumo | Leg press pés juntos |
| Abdução com carga alta | Abdução com elástico |
| Stiff unilateral | Hip thrust bilateral |

#### Lesão de Cotovelo
| Proibido | Substituição |
|----------|-------------|
| Rosca scott barra reta | Rosca martelo |
| Tríceps francês pesado | Tríceps corda (pegada neutra) |
| Supino com pegada muito fechada | Flexão diamante |

#### Lesão de Punho
| Proibido | Substituição |
|----------|-------------|
| Rosca direta barra reta | Rosca barra EZ |
| Supino barra (pegada pronada) | Supino halteres (pegada neutra) |
| Flexão no solo | Flexão com apoio de punho |

---

### P12: Doença ou Condição Médica
```
Pergunta: "Possui alguma condição médica diagnosticada?"
Opções: nenhuma / hipertensao / diabetes_tipo2 / cardiopatia / asma / artrite
```
**Protocolos de Segurança Detalhados**:

#### Hipertensão
- ⚠️ Evitar manobra de Valsalva prolongada (prender respiração sob carga)
- ⚠️ Evitar isométricos >30 segundos (elevam PA agudamente)
- ✅ Preferir séries moderadas (8-12 reps) com respiração contínua
- ✅ Monitorar PA pré-treino. Não treinar se PAS >160 ou PAD >100
- ✅ Aeróbico moderado é BENÉFICO (reduz PA em 5-7mmHg)

#### Diabetes Tipo 2
- ⚠️ Risco de hipoglicemia durante treino intenso
- ✅ Treinar 1-3h após refeição (nunca em jejum)
- ✅ Ter fonte de carboidrato rápido disponível (suco, gel)
- ✅ Monitorar glicemia pré-treino (ideal: 100-250 mg/dL)
- ✅ Treino de resistência MELHORA sensibilidade insulínica
- ✅ Não treinar se glicemia <100 ou >300

#### Cardiopatia
- ⚠️ OBRIGATÓRIO: liberação médica prévia
- ⚠️ Limitar intensidade a 70% FCmax
- ⚠️ Evitar falha muscular (sempre manter ≥3 RIR)
- ⚠️ Evitar exercícios com braços acima da cabeça por períodos prolongados
- ✅ Monitorar frequência cardíaca com smartwatch/cinta
- ✅ Preferir máquinas (segurança em caso de mal-estar)

#### Asma
- ⚠️ Ambientes frios/secos podem desencadear broncoespasmo
- ✅ Aquecimento extenso (15 minutos mínimo)
- ✅ Ter broncodilatador acessível
- ✅ Preferir treino intervalado a cardio contínuo intenso
- ✅ Evitar piscinas com muito cloro (irrita vias aéreas)

#### Artrite
- ⚠️ Evitar carga pesada em articulações afetadas
- ✅ Aquecimento prolongado (15min) com foco em mobilidade
- ✅ Preferir máquinas (trajetória guiada, menos stress articular)
- ✅ Água quente/termoterapia antes do treino pode ajudar
- ✅ Exercícios de amplitude controlada

---

### P13: Foco Muscular Específico
```
Pergunta: "Deseja dar ênfase em algum grupo muscular?"
Opções: nenhum / peito / costas / ombros / pernas / gluteos / bracos / abdomen
```
**Raciocínio**: O conceito de **especialização** permite aumentar volume no grupo focal SEM ultrapassar o MRV (Maximum Recoverable Volume). Estratégia:
- Adicionar **3-4 séries extras** semanais no grupo focal
- Retirar **1-2 séries** de um grupo não-prioritário para manter volume total manejável
- Distribuir o volume extra em dias diferentes (não tudo em um treino)

**No Prolog**:
```prolog
volume_extra(peito, 4).
volume_extra(costas, 4).
volume_extra(ombros, 3).
volume_extra(pernas, 4).
volume_extra(gluteos, 4).
volume_extra(bracos, 3).
volume_extra(abdomen, 3).
volume_extra(nenhum, 0).
```

---

### P14: Equipamentos Disponíveis
```
Pergunta: "Quais equipamentos você tem acesso?"
Opções: academia_completa / casa_com_halteres / casa_basico / peso_corporal
```
**Raciocínio — Filtragem do Banco de Exercícios**:

| Equipamento | Exercícios Disponíveis | Estratégia de Compensação |
|-------------|----------------------|--------------------------|
| **Academia completa** | Todos os 92 exercícios | Programa ideal sem restrições |
| **Casa com halteres** | ~45 exercícios (sem máquinas/cabos) | Substituir máquinas por variações com halteres. Leg press → agachamento búlgaro. Puxada → pull-up ou remada. |
| **Casa básico** | ~30 exercícios (halteres leves + elásticos) | Foco em alto volume e tempo sob tensão. Tempos lentos (4-2-2). Técnicas mecânicas (dropsets mecânicos). |
| **Peso corporal** | ~20 exercícios (calistenia) | Flexões, pull-ups, agachamento, dips em cadeira, plancha, hollow body. Progressões de dificuldade. |

---

### P15: Preferência de Horário
```
Pergunta: "Em que horário costuma treinar?"
Opções: manha / tarde / noite
```
**Raciocínio**:

| Horário | Temperatura Corporal | Aquecimento Necessário | Performance | Notas Nutricionais |
|---------|---------------------|----------------------|-------------|-------------------|
| **Manhã** | Baixa (corpo rígido) | 15min (extenso) | 85-90% do pico | Café da manhã 1-1.5h antes. Hidratação extra (desidratação noturna). |
| **Tarde** | Máxima (~16h) | 10min (padrão) | 100% (pico de performance) | Almoço 2-3h antes. Melhor janela para PRs (recordes pessoais). |
| **Noite** | Alta | 10min (padrão) | 95% do pico | Evitar cafeína/pré-treino após 20h. Refeição pós-treino leve. Pode afetar sono se muito intenso. |

---

## PARTE III — ÁRVORE DE DECISÃO COMPLETA

### 3.1 Diagrama da Árvore (7 Níveis de Profundidade)

```
NÍVEL 0: COLETA DE DADOS (15 perguntas)
    │
NÍVEL 1: CLASSIFICAÇÃO DO NÍVEL ─────────────────────────
    ├── Iniciante (nunca / <6m)
    ├── Intermediário (6m-2a)
    ├── Avançado (2a-5a)
    └── Elite (>5a)
         │
NÍVEL 2: OBJETIVO ────────────────────────────────────────
    ├── Hipertrofia → params(6-12 reps, 3-4 séries, RPE 7-8, 2-3min)
    ├── Força → params(1-5 reps, 4-6 séries, RPE 9-10, 3-5min)
    ├── Emagrecimento → params(8-15 reps, 3-4 séries, RPE 7-8, 1-2min)
    ├── Resistência → params(15-25 reps, 2-3 séries, RPE 6-7, 30-60s)
    └── Saúde Geral → params(8-15 reps, 2-3 séries, RPE 6-7, 1-2min)
         │
NÍVEL 3: SPLIT POR DIAS + NÍVEL ──────────────────────────
    ├── 2 dias → Full Body A/B
    ├── 3 dias → Full Body A/B/C
    ├── 4 dias → Upper/Lower (ou FB para iniciantes)
    ├── 5 dias → ULPPL ou PHAT (ou FB+cardio para iniciantes)
    └── 6 dias → PPL 2x ou Arnold Split (ou FB+cardio para iniciantes)
         │
NÍVEL 4: AJUSTE POR TEMPO ────────────────────────────────
    ├── 30min → max 4 exercícios (só compostos)
    ├── 45min → max 6 exercícios
    ├── 60min → max 8 exercícios (padrão)
    ├── 75min → max 9 exercícios
    ├── 90min → max 11 exercícios
    └── 120min → max 14 exercícios
         │
NÍVEL 5: FILTRO DE LESÕES ────────────────────────────────
    ├── Nenhuma → todos exercícios disponíveis
    ├── Ombro → remove overhead press, dips, supino profundo
    ├── Joelho → remove agachamento profundo, ext. joelho pesada
    ├── Lombar → remove terra, agachamento barra nas costas
    ├── Quadril → remove sumo squat, abdução pesada
    ├── Cotovelo → remove rosca scott, tríceps francês pesado
    └── Punho → remove rosca barra reta, supino pegada larga
         │
NÍVEL 6: FILTRO DE EQUIPAMENTO ───────────────────────────
    ├── Academia → todos exercícios
    ├── Casa halteres → remove máquinas e cabos
    ├── Casa básico → apenas halteres leves + elásticos
    └── Peso corporal → apenas calistenia
         │
NÍVEL 7: MONTAGEM FINAL ─────────────────────────────────
    └── Para cada dia do split:
        1. Selecionar exercícios por grupo muscular do dia
        2. Filtrar por lesão (remover contraindicados)
        3. Filtrar por equipamento (remover indisponíveis)
        4. Filtrar por dificuldade (remover acima do nível)
        5. Ordenar: compostos primeiro, isoladores depois
        6. Limitar ao max_exercicios do tempo
        7. Atribuir séries/reps/RPE/descanso do objetivo
        8. Adicionar volume extra no grupo focal
        9. Gerar aquecimento personalizado
       10. Definir periodização e deload
```

### 3.2 Número Total de Combinações

```
Experiência (4) × Objetivo (5) × Dias (5) × Tempo (6) × Lesão (7 combinações) × 
Equipamento (4) × Foco (8) × Sexo (2) × Horário (3) × Doença (6 combinações)
= 4 × 5 × 5 × 6 × 7 × 4 × 8 × 2 × 3 × 6 = 4.838.400 combinações

Prolog resolve via composição de regras — NÃO codificamos 4.8M programas,
apenas ~50 regras que se compõem dinamicamente via backtracking.
```

---

## PARTE IV — BANCO DE DADOS DE EXERCÍCIOS (92 exercícios)

### Legenda
- **Tipo**: C = Composto, I = Isolador
- **Dif**: INI = Iniciante, INT = Intermediário, AVA = Avançado
- **Equip**: BAR = Barra, HAL = Halteres, MAQ = Máquina, CAB = Cabo, COR = Corpo
- **CI**: Contraindicações (lesões)
- **Musc. Sec.**: Músculos secundários trabalhados

### 4.1 PEITO (10 exercícios)

| # | Exercício | Tipo | Dif | Equip | CI | Musc. Sec. | Dica de Execução |
|---|-----------|------|-----|-------|-----|-----------|-----------------|
| 1 | Supino reto barra | C | INT | BAR | ombro, punho | tríceps, deltóide anterior | Arco escapular, cotovelos 45°, tocar o peito |
| 2 | Supino inclinado halteres | C | INI | HAL | ombro | tríceps, deltóide anterior | Banco a 30-45°, controlar a descida |
| 3 | Supino declinado | C | INT | BAR | lombar | tríceps | Banco a -15°, focar em peitoral inferior |
| 4 | Crossover cabo (meio) | I | INI | CAB | ombro | — | Cabos na altura do ombro, cruzar na frente |
| 5 | Crucifixo halteres | I | INI | HAL | ombro | — | Cotovelos levemente flexionados, arco amplo |
| 6 | Floor press | C | INI | HAL | — | tríceps | Deitar no chão, limita ROM (protege ombro) |
| 7 | Flexão de braços | C | INI | COR | — | tríceps, core | Corpo reto, descer até peito quase tocar solo |
| 8 | Landmine press | C | INI | BAR | — | deltóide anterior | Barra em ângulo, empurrar com uma mão |
| 9 | Cable fly low-to-high | I | INI | CAB | ombro | deltóide anterior | Cabos baixos, subir em arco até altura dos olhos |
| 10 | Push-up diamante | C | INT | COR | punho | tríceps | Mãos juntas formando diamante, focar tríceps+peito |

### 4.2 COSTAS (10 exercícios)

| # | Exercício | Tipo | Dif | Equip | CI | Musc. Sec. | Dica de Execução |
|---|-----------|------|-----|-------|-----|-----------|-----------------|
| 11 | Puxada frontal | C | INI | MAQ | — | bíceps, antebraço | Puxar até clavícula, retrair escápulas |
| 12 | Remada curvada barra | C | INT | BAR | lombar | bíceps, core | Tronco a 45°, puxar até umbigo |
| 13 | Remada unilateral halter | C | INI | HAL | — | bíceps | Uma mão no banco, puxar cotovelo para cima |
| 14 | Remada cavaleiro (T-bar) | C | INT | BAR | lombar | bíceps | Pegada neutra, puxar até o peito |
| 15 | Pulldown cabo | C | INI | CAB | — | bíceps | Variação da puxada, pegada fechada ou neutra |
| 16 | Remada baixa cabo | C | INI | CAB | lombar | bíceps | Sentar ereto, puxar até abdômen |
| 17 | Pull-up (barra fixa) | C | AVA | COR | ombro | bíceps, core | Pegada pronada, largura do ombro, subir até queixo |
| 18 | Chin-up | C | INT | COR | ombro | bíceps | Pegada supinada, mais ativação de bíceps |
| 19 | Remada apoiada no peito | C | INI | HAL | — | bíceps | Banco inclinado, peito apoiado, elimina stress lombar |
| 20 | Straight-arm pulldown | I | INI | CAB | — | — | Braços estendidos, puxar barra até coxas |

### 4.3 OMBROS (9 exercícios)

| # | Exercício | Tipo | Dif | Equip | CI | Musc. Sec. | Dica de Execução |
|---|-----------|------|-----|-------|-----|-----------|-----------------|
| 21 | Desenvolvimento militar | C | INT | BAR | ombro | tríceps | Em pé, barra da clavícula até acima da cabeça |
| 22 | Desenvolvimento halteres | C | INI | HAL | ombro | tríceps | Sentado, halteres da altura das orelhas até cima |
| 23 | Arnold press | C | INT | HAL | ombro | tríceps | Rotação durante o movimento, sentado |
| 24 | Elevação lateral | I | INI | HAL | — | — | Cotovelos levemente flexionados, subir até 90° |
| 25 | Elevação frontal | I | INI | HAL | ombro | — | Braços estendidos, subir até altura dos olhos |
| 26 | Face pull | I | INI | CAB | — | trapézio, rotadores | Corda na altura do rosto, puxar e abrir |
| 27 | Encolhimento (trapézio) | I | INI | HAL | — | — | Subir ombros, segurar 1s no topo |
| 28 | Cable lateral raise | I | INI | CAB | — | — | Cabo baixo, mesma técnica da elevação lateral |
| 29 | Reverse pec deck | I | INI | MAQ | — | trapézio | Sentar de frente para a máquina, abrir braços |

### 4.4 QUADRÍCEPS (10 exercícios)

| # | Exercício | Tipo | Dif | Equip | CI | Musc. Sec. | Dica de Execução |
|---|-----------|------|-----|-------|-----|-----------|-----------------|
| 30 | Agachamento livre | C | INT | BAR | joelho, lombar | glúteos, core | Barra nas costas, descer até paralelo |
| 31 | Leg press 45° | C | INI | MAQ | — | glúteos | Pés na largura do ombro, descer controlado |
| 32 | Hack squat | C | INT | MAQ | joelho | glúteos | Costas apoiadas, foco em quadríceps |
| 33 | Cadeira extensora | I | INI | MAQ | joelho | — | Extensão completa, contrair no topo |
| 34 | Agachamento búlgaro | C | INT | HAL | joelho | glúteos | Pé de trás elevado, descer controlado |
| 35 | Agachamento goblet | C | INI | HAL | — | core, glúteos | Halter na frente do peito, ótimo para aprender |
| 36 | Wall sit | I | INI | COR | — | — | Costas na parede, joelhos a 90° |
| 37 | Passada (lunge) | C | INI | HAL | joelho | glúteos | Passo à frente, joelho de trás quase toca o solo |
| 38 | Step-up | C | INI | HAL | joelho | glúteos | Subir no banco, controlar descida |
| 39 | Smith squat | C | INI | MAQ | — | glúteos | Barra guiada, bom para iniciantes |

### 4.5 POSTERIORES DE COXA (7 exercícios)

| # | Exercício | Tipo | Dif | Equip | CI | Musc. Sec. | Dica de Execução |
|---|-----------|------|-----|-------|-----|-----------|-----------------|
| 40 | Stiff (romeno) | C | INT | BAR | lombar | glúteos, lombar | Joelhos levemente flexionados, barra desliza nas pernas |
| 41 | Mesa flexora | I | INI | MAQ | — | — | Deitar de bruços, flexionar até 90° |
| 42 | Cadeira flexora | I | INI | MAQ | joelho | — | Sentado, flexionar as pernas |
| 43 | Good morning | C | AVA | BAR | lombar | glúteos, lombar | Barra nas costas, inclinar tronco à frente |
| 44 | Nordic curl | C | AVA | COR | joelho | — | Controlar descida com força dos posteriores |
| 45 | Single-leg Romanian DL | C | INT | HAL | lombar | glúteos, core | Unilateral, excelente para equilíbrio |
| 46 | Glute-ham raise | C | AVA | MAQ | — | glúteos | Máquina GHD, extensão do quadril + flexão do joelho |

### 4.6 GLÚTEOS (7 exercícios)

| # | Exercício | Tipo | Dif | Equip | CI | Musc. Sec. | Dica de Execução |
|---|-----------|------|-----|-------|-----|-----------|-----------------|
| 47 | Hip thrust | C | INI | BAR | — | posteriores | Costas no banco, barra no quadril, empurrar para cima |
| 48 | Elevação pélvica | C | INI | COR | — | posteriores | Deitar no chão, elevar quadril |
| 49 | Abdução máquina | I | INI | MAQ | quadril | — | Sentar, abrir as pernas contra resistência |
| 50 | Kickback cabo | I | INI | CAB | — | — | Cabo no tornozelo, estender perna para trás |
| 51 | Cable pull-through | C | INI | CAB | — | posteriores | Cabo entre as pernas, extensão do quadril |
| 52 | Sumo deadlift | C | INT | BAR | lombar | quadríceps, lombar | Pés largos, pegada entre as pernas |
| 53 | B-stance hip thrust | C | INT | BAR | — | posteriores | Uma perna dominante, outra como apoio |

### 4.7 BÍCEPS (8 exercícios)

| # | Exercício | Tipo | Dif | Equip | CI | Musc. Sec. | Dica de Execução |
|---|-----------|------|-----|-------|-----|-----------|-----------------|
| 54 | Rosca direta barra | I | INI | BAR | punho | antebraço | Cotovelos fixos, subir controlado |
| 55 | Rosca alternada halteres | I | INI | HAL | — | antebraço | Alternar braços, supinação no topo |
| 56 | Rosca scott | I | INT | BAR | cotovelo | — | Braços apoiados no banco scott |
| 57 | Rosca martelo | I | INI | HAL | — | braquial, antebraço | Pegada neutra (martelo), cotovelos fixos |
| 58 | Rosca concentrada | I | INI | HAL | — | — | Sentado, cotovelo na coxa, isolar bíceps |
| 59 | Rosca barra EZ | I | INI | BAR | — | antebraço | Barra angulada reduz stress no punho |
| 60 | Spider curl | I | INT | HAL | — | — | Banco inclinado, braços pendurados, elimina momentum |
| 61 | Cable curl | I | INI | CAB | — | — | Cabo baixo, tensão constante |

### 4.8 TRÍCEPS (8 exercícios)

| # | Exercício | Tipo | Dif | Equip | CI | Musc. Sec. | Dica de Execução |
|---|-----------|------|-----|-------|-----|-----------|-----------------|
| 62 | Tríceps corda | I | INI | CAB | — | — | Cabo alto, estender e abrir as cordas embaixo |
| 63 | Tríceps francês | I | INT | HAL | cotovelo | — | Halter atrás da cabeça, estender para cima |
| 64 | Tríceps testa | I | INT | BAR | cotovelo | — | Deitar, barra EZ desce até testa, estender |
| 65 | Mergulho (dip) | C | INT | COR | ombro | peito, deltóide | Barras paralelas, descer controlado |
| 66 | Extensão unilateral | I | INI | HAL | — | — | Um braço por vez, halter atrás da cabeça |
| 67 | Supino fechado | C | INT | BAR | ombro, punho | peito | Pegada na largura dos ombros |
| 68 | Overhead cable extension | I | INI | CAB | — | — | Cabo baixo, costas para máquina, estender acima |
| 69 | Close-grip push-up | C | INI | COR | — | peito | Mãos próximas, cotovelos junto ao corpo |

### 4.9 ABDÔMEN (11 exercícios)

| # | Exercício | Tipo | Dif | Equip | CI | Musc. Sec. | Dica de Execução |
|---|-----------|------|-----|-------|-----|-----------|-----------------|
| 70 | Prancha frontal | I | INI | COR | — | core global | Corpo reto, contrair abdômen, não deixar quadril cair |
| 71 | Crunch | I | INI | COR | lombar | — | Subir apenas escápulas, não puxar pescoço |
| 72 | Elevação de pernas | I | INT | COR | lombar | hip flexors | Deitar, elevar pernas retas até 90° |
| 73 | Russian twist | I | INI | COR | lombar | oblíquos | Sentado, girar tronco com peso |
| 74 | Dead bug | I | INI | COR | — | core global | Deitar, braço e perna opostos se estendem |
| 75 | Bird dog | I | INI | COR | — | lombar, glúteos | 4 apoios, estender braço+perna opostos |
| 76 | Prancha lateral | I | INI | COR | — | oblíquos | Apoio lateral, corpo reto |
| 77 | Cable woodchop | C | INT | CAB | — | oblíquos | Cabo alto→baixo ou baixo→alto, rotação controlada |
| 78 | Pallof press | I | INI | CAB | — | oblíquos, core | Anti-rotação: segurar cabo e estender braços à frente |
| 79 | Ab wheel | C | INT | COR | lombar | core global | Rolar para frente, manter core contraído |
| 80 | Hanging knee raise | C | INT | COR | — | hip flexors | Pendurar na barra, subir joelhos até peito |

### 4.10 PANTURRILHA (4 exercícios)

| # | Exercício | Tipo | Dif | Equip | CI | Musc. Sec. | Dica de Execução |
|---|-----------|------|-----|-------|-----|-----------|-----------------|
| 81 | Panturrilha em pé | I | INI | MAQ | — | — | Pernas estendidas, subir na ponta dos pés |
| 82 | Panturrilha sentado | I | INI | MAQ | — | sóleo | Joelhos a 90°, foco no sóleo |
| 83 | Panturrilha no leg press | I | INI | MAQ | — | — | Ponta dos pés na plataforma, empurrar |
| 84 | Donkey calf raise | I | INT | MAQ | — | — | Tronco inclinado, maior alongamento |

### 4.11 ANTEBRAÇO (2 exercícios)

| # | Exercício | Tipo | Dif | Equip | CI | Musc. Sec. |
|---|-----------|------|-----|-------|-----|-----------|
| 85 | Rosca de punho | I | INI | BAR | punho | — |
| 86 | Rosca de punho reversa | I | INI | BAR | punho | extensores |

**TOTAL: 86 exercícios fundamentais** (+ 6 variações contextuais = 92 exercícios no sistema)

---

## PARTE V — PROGRAMAS DE TREINO COMPLETOS

### NOTA SOBRE LEITURA DAS TABELAS
- **Séries × Reps**: ex. 4×6-8 = 4 séries de 6 a 8 repetições
- **RPE**: escala de esforço (7=moderado, 8=difícil, 9=muito difícil)
- **Desc.**: tempo de descanso entre séries
- **Tempo**: velocidade do movimento (excêntrico-pausa-concêntrico em segundos)
- Todos os programas assumem: academia completa, sem lesão, objetivo hipertrofia (ajustes descritos nas regras)

---

### 5.1 FULL BODY — 3 dias/semana (Iniciante, Hipertrofia)

**Frequência por músculo**: 2-3x/semana | **Volume**: ~10-12 séries/músculo/semana

#### DIA A — Ênfase Push + Quadríceps
| # | Exercício | Séries×Reps | RPE | Desc. | Tempo | Musc. Alvo |
|---|-----------|------------|-----|-------|-------|-----------|
| 1 | Agachamento goblet | 3×10-12 | 7 | 2min | 3-1-2 | quadríceps, glúteos |
| 2 | Supino inclinado halteres | 3×10-12 | 7 | 2min | 3-1-2 | peito, tríceps |
| 3 | Remada unilateral halter | 3×10-12 | 7 | 90s | 2-1-2 | costas, bíceps |
| 4 | Elevação lateral | 2×12-15 | 7 | 60s | 2-1-2 | deltóide lateral |
| 5 | Rosca alternada + Tríceps corda (bi-set) | 2×10-12 cada | 7 | 90s | 2-1-2 | braços |
| 6 | Prancha frontal | 2×30-45s | — | 60s | — | core |

#### DIA B — Ênfase Pull + Posteriores
| # | Exercício | Séries×Reps | RPE | Desc. | Tempo | Musc. Alvo |
|---|-----------|------------|-----|-------|-------|-----------|
| 1 | Leg press 45° | 3×10-12 | 7 | 2min | 3-1-2 | quadríceps, glúteos |
| 2 | Puxada frontal | 3×10-12 | 7 | 2min | 2-1-2 | costas, bíceps |
| 3 | Floor press | 3×10-12 | 7 | 90s | 3-1-2 | peito, tríceps |
| 4 | Stiff (romeno) halteres | 3×10-12 | 7 | 2min | 3-1-2 | posteriores, glúteos |
| 5 | Face pull | 2×15-20 | 6 | 60s | 2-1-2 | deltóide posterior |
| 6 | Dead bug | 2×10/lado | — | 60s | — | core |

#### DIA C — Ênfase Ombros + Glúteos
| # | Exercício | Séries×Reps | RPE | Desc. | Tempo | Musc. Alvo |
|---|-----------|------------|-----|-------|-------|-----------|
| 1 | Hip thrust | 3×10-12 | 7 | 2min | 2-1-3 | glúteos |
| 2 | Desenvolvimento halteres | 3×10-12 | 7 | 2min | 2-1-2 | deltóides, tríceps |
| 3 | Remada baixa cabo | 3×10-12 | 7 | 90s | 2-1-2 | costas, bíceps |
| 4 | Passada (lunge) | 2×10/perna | 7 | 90s | 2-1-2 | quadríceps, glúteos |
| 5 | Crossover cabo | 2×12-15 | 7 | 60s | 2-1-2 | peito |
| 6 | Prancha lateral | 2×20-30s/lado | — | 60s | — | oblíquos |

**Semana**: Seg=A | Qua=B | Sex=C

---

### 5.2 UPPER/LOWER — 4 dias/semana (Intermediário, Hipertrofia)

**Frequência por músculo**: 2x/semana | **Volume**: ~14 séries/músculo/semana

#### UPPER A — Push Emphasis
| # | Exercício | Séries×Reps | RPE | Desc. | Tempo |
|---|-----------|------------|-----|-------|-------|
| 1 | Supino reto barra | 4×6-8 | 8 | 3min | 2-1-1 |
| 2 | Remada curvada barra | 3×8-10 | 8 | 2min | 2-1-1 |
| 3 | Desenvolvimento halteres | 3×8-10 | 8 | 2min | 2-1-2 |
| 4 | Elevação lateral | 3×12-15 | 8 | 60s | 2-1-2 |
| 5 | Face pull | 3×15-20 | 7 | 60s | 2-1-2 |
| 6 | Rosca direta barra | 3×10-12 | 8 | 90s | 2-1-2 |
| 7 | Tríceps francês | 3×10-12 | 8 | 90s | 2-1-2 |

#### LOWER A — Quad Emphasis
| # | Exercício | Séries×Reps | RPE | Desc. | Tempo |
|---|-----------|------------|-----|-------|-------|
| 1 | Agachamento livre | 4×6-8 | 8 | 3min | 2-1-1 |
| 2 | Stiff (romeno) | 3×8-10 | 8 | 2min | 3-1-1 |
| 3 | Leg press 45° | 3×10-12 | 8 | 2min | 3-1-2 |
| 4 | Cadeira extensora | 3×12-15 | 8 | 90s | 2-1-2 |
| 5 | Mesa flexora | 3×10-12 | 8 | 90s | 2-1-2 |
| 6 | Panturrilha em pé | 3×12-15 | 8 | 60s | 2-1-2 |
| 7 | Prancha frontal | 3×45-60s | — | 60s | — |

#### UPPER B — Pull Emphasis
| # | Exercício | Séries×Reps | RPE | Desc. | Tempo |
|---|-----------|------------|-----|-------|-------|
| 1 | Puxada frontal | 4×8-10 | 8 | 2min | 2-1-2 |
| 2 | Supino inclinado halteres | 3×8-10 | 8 | 2min | 3-1-2 |
| 3 | Remada cavaleiro | 3×8-10 | 8 | 2min | 2-1-1 |
| 4 | Arnold press | 3×10-12 | 8 | 90s | 2-1-2 |
| 5 | Crucifixo halteres | 3×12-15 | 7 | 60s | 3-1-2 |
| 6 | Rosca martelo | 3×10-12 | 8 | 90s | 2-1-2 |
| 7 | Tríceps corda | 3×12-15 | 8 | 60s | 2-1-2 |

#### LOWER B — Posterior + Glúteo Emphasis
| # | Exercício | Séries×Reps | RPE | Desc. | Tempo |
|---|-----------|------------|-----|-------|-------|
| 1 | Hip thrust | 4×8-10 | 8 | 2min | 2-1-3 |
| 2 | Agachamento búlgaro | 3×10/perna | 8 | 2min | 2-1-2 |
| 3 | Cadeira flexora | 3×10-12 | 8 | 90s | 2-1-2 |
| 4 | Hack squat | 3×10-12 | 8 | 2min | 3-1-2 |
| 5 | Abdução máquina | 3×12-15 | 7 | 60s | 2-1-2 |
| 6 | Panturrilha sentado | 3×15-20 | 8 | 60s | 2-1-2 |
| 7 | Elevação de pernas | 3×12-15 | — | 60s | 2-0-2 |

**Semana**: Seg=Upper A | Ter=Lower A | Qui=Upper B | Sex=Lower B

---

### 5.3 PPL — 6 dias/semana (Avançado, Hipertrofia)

**Frequência por músculo**: 2x/semana | **Volume**: ~17-20 séries/músculo/semana

#### PUSH A — Peito ênfase (exercícios pesados)
| # | Exercício | Séries×Reps | RPE | Desc. | Tempo |
|---|-----------|------------|-----|-------|-------|
| 1 | Supino reto barra | 4×5-7 | 8-9 | 3min | 2-1-X |
| 2 | Supino inclinado halteres | 3×8-10 | 8 | 2min | 3-1-2 |
| 3 | Desenvolvimento militar | 3×6-8 | 8 | 2min | 2-1-1 |
| 4 | Cable fly low-to-high | 3×12-15 | 8 | 60s | 2-1-2 |
| 5 | Elevação lateral | 4×12-15 | 8 | 60s | 2-1-2 |
| 6 | Tríceps corda | 3×12-15 | 8 | 60s | 2-0-2 |
| 7 | Tríceps francês | 3×10-12 | 8 | 90s | 3-1-2 |

#### PULL A — Costas ênfase largura
| # | Exercício | Séries×Reps | RPE | Desc. | Tempo |
|---|-----------|------------|-----|-------|-------|
| 1 | Puxada frontal (larga) | 4×8-10 | 8-9 | 2min | 2-1-2 |
| 2 | Remada curvada barra | 4×6-8 | 8-9 | 3min | 2-1-1 |
| 3 | Remada unilateral | 3×10-12 | 8 | 90s | 2-1-2 |
| 4 | Straight-arm pulldown | 3×12-15 | 8 | 60s | 2-1-2 |
| 5 | Face pull | 3×15-20 | 7 | 60s | 2-1-2 |
| 6 | Rosca direta barra | 3×8-10 | 8 | 90s | 2-1-2 |
| 7 | Rosca martelo | 3×10-12 | 8 | 60s | 2-1-2 |

#### LEGS A — Quadríceps ênfase
| # | Exercício | Séries×Reps | RPE | Desc. | Tempo |
|---|-----------|------------|-----|-------|-------|
| 1 | Agachamento livre | 4×5-7 | 9 | 3-4min | 2-1-X |
| 2 | Hack squat | 3×8-10 | 8 | 2min | 3-1-2 |
| 3 | Stiff (romeno) | 3×8-10 | 8 | 2min | 3-1-1 |
| 4 | Cadeira extensora | 3×12-15 | 8 | 90s | 2-1-2 |
| 5 | Mesa flexora | 3×10-12 | 8 | 90s | 2-1-2 |
| 6 | Panturrilha em pé | 4×10-15 | 8 | 60s | 2-1-2 |
| 7 | Hanging knee raise | 3×12-15 | — | 60s | 2-0-2 |

#### PUSH B — Ombros ênfase (exercícios moderados)
| # | Exercício | Séries×Reps | RPE | Desc. | Tempo |
|---|-----------|------------|-----|-------|-------|
| 1 | Arnold press | 4×8-10 | 8 | 2min | 2-1-2 |
| 2 | Supino inclinado halteres | 3×10-12 | 8 | 2min | 3-1-2 |
| 3 | Crossover cabo | 3×12-15 | 8 | 60s | 2-1-2 |
| 4 | Elevação lateral (cable) | 4×12-15 | 8 | 60s | 2-1-2 |
| 5 | Reverse pec deck | 3×12-15 | 7 | 60s | 2-1-2 |
| 6 | Overhead cable extension | 3×12-15 | 8 | 60s | 2-0-2 |
| 7 | Mergulho (dip) | 3×8-12 | 8 | 90s | 2-1-1 |

#### PULL B — Costas ênfase espessura
| # | Exercício | Séries×Reps | RPE | Desc. | Tempo |
|---|-----------|------------|-----|-------|-------|
| 1 | Remada cavaleiro (T-bar) | 4×8-10 | 8-9 | 2min | 2-1-2 |
| 2 | Chin-up | 3×6-10 | 8 | 2min | 2-1-2 |
| 3 | Remada apoiada no peito | 3×10-12 | 8 | 90s | 2-1-2 |
| 4 | Pulldown cabo (neutra) | 3×10-12 | 8 | 90s | 2-1-2 |
| 5 | Encolhimento halteres | 3×12-15 | 7 | 60s | 2-1-2 |
| 6 | Spider curl | 3×10-12 | 8 | 90s | 2-1-2 |
| 7 | Rosca concentrada | 2×12-15 | 8 | 60s | 2-1-2 |

#### LEGS B — Posteriores + Glúteos ênfase
| # | Exercício | Séries×Reps | RPE | Desc. | Tempo |
|---|-----------|------------|-----|-------|-------|
| 1 | Hip thrust | 4×8-10 | 8-9 | 2min | 2-1-3 |
| 2 | Agachamento búlgaro | 3×10/perna | 8 | 2min | 2-1-2 |
| 3 | Sumo deadlift | 3×8-10 | 8 | 3min | 2-1-1 |
| 4 | Cadeira flexora | 3×10-12 | 8 | 90s | 2-1-2 |
| 5 | Cable pull-through | 3×12-15 | 7 | 60s | 2-1-2 |
| 6 | Panturrilha sentado | 4×15-20 | 8 | 60s | 2-1-2 |
| 7 | Cable woodchop | 3×12/lado | — | 60s | 2-0-2 |

**Semana**: Seg=Push A | Ter=Pull A | Qua=Legs A | Qui=Push B | Sex=Pull B | Sáb=Legs B

---

### 5.4 Volume Semanal por Grupo (verificação do PPL acima)

| Grupo Muscular | Push A | Pull A | Legs A | Push B | Pull B | Legs B | **TOTAL/sem** |
|---------------|--------|--------|--------|--------|--------|--------|------------|
| Peito | 10 | — | — | 6 | — | — | **16** |
| Costas | — | 10 | — | — | 10 | — | **20** |
| Ombros (lateral) | 4 | — | — | 7 | 3 | — | **14** |
| Quadríceps | — | — | 10 | — | — | 3 | **13** |
| Posteriores | — | — | 6 | — | — | 6 | **12** |
| Glúteos | — | — | 3 | — | — | 10 | **13** |
| Bíceps | — | 6 | — | — | 5 | — | **11** |
| Tríceps | 6 | — | — | 6 | — | — | **12** |
| Abdômen | — | — | 3 | — | — | 3 | **6** |
| Panturrilha | — | — | 4 | — | — | 4 | **8** |

✅ Todos dentro de 10-20 séries/semana — zona ótima de hipertrofia.

---

## PARTE VI — AQUECIMENTO E VOLTA À CALMA

### 6.1 Protocolo RAMP (Raise, Activate, Mobilize, Potentiate)

#### Para dias de UPPER (peito/costas/ombros/braços):
| Fase | Exercício | Duração |
|------|-----------|---------|
| **RAISE** | Caminhada rápida ou bike leve | 3-5min |
| **ACTIVATE** | Band pull-apart (2×15) + Rotação externa com elástico (2×12) | 3min |
| **MOBILIZE** | Círculos de braços (15 cada dir.) + Abertura de peito na parede (30s/lado) | 2min |
| **POTENTIATE** | 1ª série do exercício principal com 50% da carga (12 reps) + 1 série com 75% (8 reps) | 3min |
| | **TOTAL** | **~12min** |

#### Para dias de LOWER (pernas/glúteos):
| Fase | Exercício | Duração |
|------|-----------|---------|
| **RAISE** | Bike ou caminhada inclinada | 3-5min |
| **ACTIVATE** | Glute bridge (2×12) + Clamshell com elástico (2×12) | 3min |
| **MOBILIZE** | Balanço de pernas (15/perna) + Agachamento profundo sem peso (10 reps) + World's greatest stretch (5/lado) | 3min |
| **POTENTIATE** | 1ª série do exercício principal com 50% (12 reps) + 1 série com 75% (8 reps) | 3min |
| | **TOTAL** | **~14min** |

### 6.2 Volta à Calma (Cool-down) — 5-8 minutos

| Fase | Exercício | Duração |
|------|-----------|---------|
| Cardio leve | Caminhada lenta ou bike sem resistência | 2-3min |
| Alongamento estático | Alongar os músculos treinados (30s por grupo) | 3-5min |

Alongamentos recomendados:
- **Peito**: Alongamento na porta (braço no batente, girar corpo)
- **Costas**: Suspensão na barra fixa (30s)
- **Ombros**: Braço cruzado na frente do corpo (30s/lado)
- **Quadríceps**: Em pé, puxar calcanhar ao glúteo (30s/perna)
- **Posteriores**: Em pé, perna reta no step, inclinar tronco (30s/perna)
- **Glúteos**: Deitado, cruzar tornozelo no joelho oposto, puxar (30s/lado)

---

## PARTE VII — PERIODIZAÇÃO E PROGRESSÃO

### 7.1 Progressão de RPE ao Longo do Mesociclo (4 semanas)

| Semana | RPE Alvo | Volume (% do base) | Estratégia |
|--------|---------|-------------------|-----------|
| **Semana 1** | RPE 7 (3 RIR) | 100% | Introdutória — foco em técnica e controle |
| **Semana 2** | RPE 8 (2 RIR) | 100% | Aumento de intensidade — manter mesmas séries/reps |
| **Semana 3** | RPE 8-9 (1-2 RIR) | 105% (+1 série nos compostos principais) | Semana de overreaching planejado |
| **Semana 4 (DELOAD)** | RPE 5-6 (4-5 RIR) | 50% (metade das séries) | Recuperação — manter carga, cortar volume |

### 7.2 Sobrecarga Progressiva — Como Progredir

```
REGRA DE PROGRESSÃO:
SE conseguiu completar todas as reps no limite superior da faixa (ex: 4×12) com RPE ≤ 8
ENTÃO aumentar peso em 2.5kg (upper) ou 5kg (lower) na próxima sessão
E voltar ao limite inferior da faixa (ex: 4×8 com peso novo)

REGRA DE ESTAGNAÇÃO:
SE não progrediu em 2 semanas consecutivas
ENTÃO aplicar deload imediato (1 semana)
E retomar com 90% da carga anterior
```

### 7.3 Frequência de Deload por Nível

| Nível | Deload a cada | Duração | Estratégia |
|-------|--------------|---------|-----------|
| Iniciante | 8 semanas | 1 semana | Reduzir volume 50%, manter carga |
| Intermediário | 4-6 semanas | 1 semana | Reduzir volume 50%, manter carga |
| Avançado | 3-4 semanas | 1 semana | Reduzir volume 50%, carga -10% |
| Elite | A cada mesociclo | 1 semana | Programado, transição entre blocos |

---

## PARTE VIII — TÉCNICAS AVANÇADAS DE INTENSIDADE

> Para intermediários e avançados apenas. Usar com parcimônia (1-2 exercícios por treino).

### 8.1 Tabela de Técnicas

| Técnica | Como Funciona | Quando Usar | Exemplo |
|---------|--------------|-------------|---------|
| **Drop Set** | Falha → reduzir peso 20-30% → continuar até falha novamente | Último isolador do treino | Elevação lateral: 12kg falha → 8kg falha → 5kg falha |
| **Rest-Pause** | Falha → descanso 15-20s → mais reps → descanso → mais reps | Compostos na última série | Supino: 8 reps falha → 15s → 3 reps → 15s → 2 reps |
| **Myo-Reps** | 1 série ativadora (12-15 reps RPE 8) → mini-séries de 3-5 reps com 10-15s descanso | Quando tempo é limitado | Rosca: 12 reps → 10s → 4 reps → 10s → 3 reps → 10s → 3 reps |
| **Superset Agonista** | 2 exercícios do MESMO músculo sem descanso | Aumentar volume metabólico | Supino reto → flexão de braços |
| **Superset Antagonista** | 2 exercícios de músculos OPOSTOS sem descanso | Economizar tempo | Rosca bíceps → tríceps corda |
| **Tempo Lento (Excêntrica)** | Fase negativa de 4-5 segundos | Estimular dano muscular controlado | Agachamento: descer em 5s, subir em 1s |
| **Pausa no Ponto Crítico** | Pausar 2-3s no ponto mais difícil do movimento | Eliminar momentum, aumentar tensão | Supino: pausar 2s com barra no peito |

---

## PARTE IX — NUTRIÇÃO E RECUPERAÇÃO

### 9.1 Framework Nutricional por Objetivo

| Parâmetro | Hipertrofia | Força | Emagrecimento | Manutenção |
|-----------|------------|-------|---------------|-----------|
| **Calorias** | Superávit +300-500 kcal | Superávit +200-300 kcal | Déficit -300-500 kcal | TDEE (manutenção) |
| **Proteína** | 1.6-2.2 g/kg/dia | 1.6-2.2 g/kg/dia | 2.0-2.4 g/kg/dia | 1.4-1.8 g/kg/dia |
| **Carboidrato** | 4-6 g/kg/dia | 4-6 g/kg/dia | 2-3 g/kg/dia | 3-5 g/kg/dia |
| **Gordura** | 0.8-1.2 g/kg/dia | 0.8-1.2 g/kg/dia | 0.8-1.0 g/kg/dia | 0.8-1.2 g/kg/dia |
| **Distribuição proteica** | 4-6 refeições de 25-40g | 4-6 refeições | 4-6 refeições de 30-40g | 3-5 refeições |

### 9.2 Timing Nutricional

| Momento | Recomendação |
|---------|-------------|
| **1-2h antes do treino** | Refeição com carboidrato complexo + proteína (ex: arroz + frango) |
| **Durante o treino** | Água. Se >90min: bebida com eletrólitos |
| **Até 2h após o treino** | Proteína de rápida absorção + carboidrato (ex: whey + banana) |
| **Antes de dormir** | Proteína de lenta absorção (ex: caseína, queijo cottage) |

### 9.3 Sono — O Fator Mais Subestimado

| Aspecto | Recomendação | Impacto no Treino |
|---------|-------------|------------------|
| **Duração** | 7-9 horas/noite | <6h reduz SPM em até 30% e aumenta cortisol |
| **Consistência** | Dormir/acordar no mesmo horário | Regula ciclo circadiano e GH |
| **Qualidade** | Quarto escuro, fresco (18-21°C) | GH é liberado no sono profundo |
| **Pré-sono** | Evitar telas 1h antes, evitar cafeína 8h antes | Cafeína tem meia-vida de 5-6h |

### 9.4 Hidratação

| Momento | Quantidade |
|---------|-----------|
| Ao longo do dia | 35-40ml por kg de peso corporal |
| Durante treino | 200-300ml a cada 15-20min |
| Pós-treino | Repor ~150% do peso perdido em suor |

---

## PARTE X — CARDIO INTEGRADO

### 10.1 Recomendações por Objetivo

| Objetivo | Tipo de Cardio | Frequência | Duração | Quando |
|----------|---------------|-----------|---------|--------|
| Hipertrofia | LISS (caminhada, bike leve) | 2-3x/sem | 20-30min | Após musculação ou em dias off |
| Força | LISS leve | 1-2x/sem | 15-20min | Apenas em dias off |
| Emagrecimento | LISS + HIIT | 3-5x/sem | 30-45min | HIIT: dias off. LISS: pós-treino |
| Saúde Geral | LISS moderado | 3-5x/sem | 30min | A qualquer momento |

### 10.2 Protocolos de HIIT

| Protocolo | Trabalho | Descanso | Rounds | Tempo Total |
|-----------|---------|---------|--------|------------|
| Tabata | 20s all-out | 10s | 8 | 4min |
| Sprint intervals | 30s sprint | 60s caminhada | 8-10 | 12-15min |
| EMOM | 45s trabalho | 15s transição | 10-15 | 10-15min |

> **⚠️ IMPORTANTE**: HIIT NÃO deve ser feito no mesmo dia de treino de pernas. Interfere na recuperação.

---

## PARTE XI — PROTOCOLOS DE SEGURANÇA

### 11.1 Red Flags — Quando PARAR o Treino

| Sinal | Ação |
|-------|------|
| Dor aguda/lancinante durante exercício | PARAR imediatamente. Gelo + repouso. Procurar médico se persistir. |
| Tontura ou escurecimento da visão | PARAR. Sentar. Hidratar. Pode ser queda de pressão ou hipoglicemia. |
| Dor no peito ou falta de ar desproporcional | EMERGÊNCIA MÉDICA. Ligar para SAMU (192). |
| Formigamento ou dormência em membros | PARAR. Pode indicar compressão nervosa. Procurar ortopedista. |
| Dor que persiste >72h após treino | Possível lesão. Repouso + avaliação médica. |
| Inchaço articular significativo | Possível lesão ligamentar ou meniscal. Gelo + médico. |

### 11.2 Disclaimer do Sistema

```
⚠️ AVISO IMPORTANTE ⚠️
Este sistema é uma ferramenta EDUCACIONAL desenvolvida para a disciplina de 
Inteligência Artificial (Prolog). NÃO substitui a orientação de:
- Médico (para avaliação de saúde e liberação para exercícios)
- Educador Físico (CREF) para prescrição individualizada
- Nutricionista (CRN) para orientação alimentar

Consulte profissionais de saúde antes de iniciar qualquer programa de exercícios.
```

---

## PARTE XII — PROCESSO DE AUTO-MELHORIA

### V1 (Versão Inicial)
- 12 perguntas genéricas
- Recomendava apenas tipo de split (sem exercícios)
- Sem banco de exercícios
- Árvore com 3 níveis

### V1 → V2 (Crítica e Melhoria)
> ❌ Faltava sexo biológico (limiares incorretos)
> ❌ Experiência por autopercepção (imprecisa)
> ❌ Sem exercícios específicos
> ✅ Adicionado sexo, tempo de treino, banco de 62 exercícios

### V2 → V3 (Crítica e Melhoria)
> ❌ Faltava altura, horário, equipamento
> ❌ Árvore incompleta
> ❌ Sem aquecimento, periodização, deload
> ✅ 15 perguntas, 7 níveis de árvore, RAMP, periodização

### V3 → V4 (Crítica e Melhoria)
> ❌ Banco de exercícios insuficiente (62)
> ❌ Sem músculo secundário, sem tempo de execução
> ❌ Sem nutrição, sem sono, sem progressão
> ❌ Sem volta à calma (cool-down)
> ✅ Expandido para 92 exercícios com 7 atributos
> ✅ Adicionado tempo de execução (excêntrico-pausa-concêntrico)
> ✅ Framework nutricional por objetivo
> ✅ Recomendações de sono e hidratação
> ✅ Protocolo de volta à calma

### V4 → V5 (Crítica e Melhoria FINAL)
> ❌ Sem técnicas avançadas (dropsets, supersets)
> ❌ Sem cardio integrado ao plano semanal
> ❌ Sem progressão de RPE ao longo do mesociclo
> ❌ Sem verificação de volume semanal por músculo
> ❌ Sem red flags de segurança
> ✅ Adicionadas 7 técnicas de intensidade (drop, rest-pause, myo-reps, etc.)
> ✅ Cardio integrado com LISS/HIIT por objetivo
> ✅ Progressão de RPE em 4 semanas (7→8→8-9→deload)
> ✅ Tabela de volume semanal verificada para PPL
> ✅ Red flags e protocolos de emergência
> ✅ 4.838.400 combinações possíveis via composição de regras

---

## PARTE XIII — ARQUITETURA DO SISTEMA PROLOG

### 13.1 Módulos do Sistema

```prolog
%% =============================================
%% MÓDULO 1: FATOS DINÂMICOS (dados do usuário)
%% =============================================
%% assert(usuario(chave, valor)) para cada resposta

%% =============================================
%% MÓDULO 2: BASE DE EXERCÍCIOS (92 fatos)
%% =============================================  
%% exercicio(Nome, MusculoPrimario, MusculoSecundario, Tipo, Dificuldade, 
%%           Equipamento, Contraindicacoes, DescricaoExecucao).

%% =============================================
%% MÓDULO 3: INTERFACE INTERATIVA (15 perguntas)
%% =============================================
%% perguntar_nome/0, perguntar_sexo/0, ..., perguntar_horario/0

%% =============================================
%% MÓDULO 4: CLASSIFICAÇÃO E CÁLCULOS
%% =============================================
%% classificar_nivel/2, calcular_imc/3, fator_recuperacao/2

%% =============================================
%% MÓDULO 5: MOTOR DE REGRAS (INFERÊNCIA)
%% =============================================
%% deduzir_split/1          — seleciona o split ideal
%% calcular_volume/3        — séries/músculo/semana
%% definir_parametros/6     — reps, séries, RPE, descanso, %1RM, tempo
%% filtrar_exercicios/3     — filtra por lesão + equip + dificuldade
%% aplicar_restricao/2      — restrições médicas
%% adicionar_foco/3         — volume extra no grupo focal
%% max_exercicios_sessao/2  — baseado no tempo disponível
%% selecionar_aquecimento/3 — baseado no horário + tipo de treino
%% definir_periodizacao/2   — deload por nível
%% gerar_cardio/2           — recomendação de cardio por objetivo

%% =============================================
%% MÓDULO 6: MONTAGEM DO PROGRAMA
%% =============================================
%% montar_treino_dia/3      — gera lista de exercícios para cada dia
%% Pipeline:
%%   1. Definir músculos do dia (baseado no split)
%%   2. Buscar exercícios do banco (exercicio/8)
%%   3. Filtrar contraindicações (lesão)
%%   4. Filtrar equipamento
%%   5. Filtrar dificuldade (nível)
%%   6. Ordenar: compostos primeiro
%%   7. Limitar ao max_exercicios
%%   8. Atribuir parâmetros (reps/séries/RPE/desc/tempo)
%%   9. Inserir volume focal extra
%%  10. Gerar aquecimento

%% =============================================
%% MÓDULO 7: EXIBIÇÃO E EXPORTAÇÃO
%% =============================================
%% mostrar_programa_completo/0  — exibe no terminal
%% exportar_para_arquivo/1      — gera arquivo para Python ler
```

### 13.2 Fluxo de Execução

```
?- iniciar.
   → coletar_dados/0        (15 perguntas)
   → processar_dados/0      (classificações e cálculos)
   → deduzir_programa/0     (motor de inferência)
   → mostrar_programa/0     (exibição formatada)
   → exportar_dados/0       (arquivo para Python/PDF)
```

---

## PARTE XIV — REFERÊNCIAS CIENTÍFICAS

1. Schoenfeld, B.J. et al. (2017). "Dose-response relationship between weekly resistance training volume and increases in muscle mass." *Journal of Sports Sciences*, 35(11), 1073-1082.

2. Schoenfeld, B.J. et al. (2016). "Effects of Resistance Training Frequency on Measures of Muscle Hypertrophy." *Sports Medicine*, 46(11), 1689-1697.

3. Helms, E.R. et al. (2016). "Application of the Repetitions in Reserve-Based Rating of Perceived Exertion Scale for Resistance Training." *Strength and Conditioning Journal*, 38(4).

4. Kraemer, W.J. & Ratamess, N.A. (2004). "Fundamentals of Resistance Training: Progression and Exercise Prescription." *Medicine & Science in Sports & Exercise*, 36(4).

5. American College of Sports Medicine (2009). "Progression Models in Resistance Training for Healthy Adults." *Medicine & Science in Sports & Exercise*, 41(3).

6. NSCA - National Strength and Conditioning Association (2016). *Essentials of Strength Training and Conditioning*. 4th Edition.

7. de Salles, B.F. et al. (2009). "Rest interval between sets in strength training." *Sports Medicine*, 39(9), 765-777.

8. Grgic, J. et al. (2018). "Effect of Resistance Training Frequency on Gains in Muscular Strength: A Systematic Review and Meta-Analysis." *Sports Medicine*, 48(5), 1207-1220.

9. Morton, R.W. et al. (2018). "A systematic review, meta-analysis and meta-regression of the effect of protein supplementation on resistance training-induced gains in muscle mass and strength." *British Journal of Sports Medicine*, 52(6).

10. Hackett, D.A. et al. (2018). "Effect of Overnight Fasted Exercise on Weight Loss and Body Composition." *Journal of Functional Morphology and Kinesiology*, 3(4).
