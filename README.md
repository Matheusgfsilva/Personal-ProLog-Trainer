# Personal-ProLog-Trainer

Sistema especialista de treinamento físico em SWI-Prolog, implementado a
partir de [`documento_completo_sistema_especialista.md`](documento_completo_sistema_especialista.md):
15 perguntas → inferência → programa de treino completo, com aquecimento,
periodização, nutrição e protocolos de segurança.

O motor de inferência é o próprio Prolog: encadeamento para trás, unificação
e backtracking. Não existem 4,8 milhões de programas codificados — existem
cerca de 60 regras que se compõem.

---

## Instalação

```bash
brew install swi-prolog     # macOS
sudo apt install swi-prolog # Debian/Ubuntu
```

Testado com SWI-Prolog 10.0.2.

## Uso

```bash
./run.sh web                # interface no navegador (http://localhost:8080)
./run.sh                    # questionário interativo no terminal
./run.sh demo intermediario # programa a partir de um perfil pronto
./run.sh test               # suíte de testes
./run.sh repl               # REPL com o sistema carregado
./run.sh export prog.txt    # exporta o relatório para arquivo
```

Ou diretamente:

```bash
swipl src/main.pl
?- iniciar.                 % questionário completo
?- ajuda.                   % lista de comandos
?- demo(clinico).           % perfil de exemplo
?- diagnostico.             % mostra o que cada filtro removeu e por quê
?- explicar_pergunta(dias). % o raciocínio por trás de uma pergunta
?- exportar('meu.txt').
```

Nas perguntas do terminal, responda com o **número** da opção ou com o
**nome** dela. Em listas numéricas (dias, minutos) o valor literal tem
precedência: digitar `4` em "quantos dias" significa 4 dias, não a quarta
opção.

---

## Interface web

```bash
./run.sh web        # ou ./run.sh web 3000 para outra porta
```

O comando sobe um servidor HTTP em SWI-Prolog e abre o navegador. Tema claro
(branco e azul) e escuro, com alternância manual — a escolha fica salva no
navegador; sem escolha manual, segue o tema do sistema operacional.

**O motor de inferência continua sendo o Prolog.** O navegador não tem
nenhuma regra de treino: ele monta o formulário a partir de
`GET /api/metadados` (que deriva dos fatos `campo/3`), envia as respostas
para `POST /api/programa` e desenha o JSON que volta. Acrescentar um
`campo/3` no Prolog faz surgir um campo novo na tela sem tocar em
JavaScript.

| Rota | O que faz |
|---|---|
| `GET /` | a página |
| `GET /api/metadados` | as 15 perguntas, seus tipos, domínios e explicações |
| `GET /api/exemplo?nome=X` | respostas de um perfil de exemplo |
| `POST /api/programa` | recebe as respostas, devolve o programa deduzido |

Duas decisões que a versão web exigiu:

- **`resposta/2` virou `thread_local`.** Cada requisição HTTP roda em sua
  própria thread; sem isso, dois usuários simultâneos sobrescreveriam as
  respostas um do outro. No modo terminal nada muda — só existe uma thread.
- **Validação no servidor, não no navegador.** `api.pl` reaproveita os tipos
  de `campo/3` para checar domínio e faixa de cada resposta. Um valor fora do
  domínio vira `400` com a lista de erros; nada inválido chega ao motor.

Quem for rodar precisa do SWI-Prolog instalado — é a mesma exigência da
versão de terminal. Não há CDN nem build: a página é servida pelo próprio
processo Prolog e funciona offline.

### Perfis de exemplo

| Perfil | Cenário exercitado |
|---|---|
| `iniciante` | Full Body 3x, sem restrições |
| `intermediario` | Upper/Lower 4x com foco em glúteos |
| `avancado` | PPL 6x, 90min, foco em costas |
| `elite` | Força, 6x, 120min — exercita o orçamento de tempo |
| `lesionado` | Lesão de ombro + lombar — exercita substituições |
| `clinico` | 68 anos, hipertensão + cardiopatia + joelho |
| `casa` | Só peso corporal — exercita o filtro de equipamento |

---

## Arquitetura

Um módulo por responsabilidade, dependências acíclicas:

```
main.pl              ponto de entrada e comandos
├── servidor.pl      interface web: rotas HTTP e arquivos estáticos
│   └── api.pl       validação da entrada JSON e serialização do programa
├── perguntas.pl     interface de terminal (15 perguntas, dirigida por dados)
│   └── validacao.pl leitura e validação de entrada
├── relatorio.pl     relatório de terminal e exportação em texto
├── perfis.pl        perfis de exemplo
├── montagem.pl      motor de montagem do programa
│   ├── filtros.pl   pipeline de filtragem de exercícios
│   ├── aquecimento.pl  protocolo RAMP e volta à calma
│   └── perfil.pl    camada derivada: respostas + regras → conhecimento
│       ├── usuario.pl       fatos dinâmicos (único módulo com assert/retract)
│       ├── classificacao.pl regras puras de classificação
│       ├── regras.pl        tabelas de decisão
│       └── exercicios.pl    base de conhecimento (92 exercícios)
├── seguranca.pl     protocolos médicos, contraindicações clínicas, red flags
└── nutricao.pl      framework nutricional, sono, hidratação

web/
├── index.html       casca da página
├── estilo.css       tema claro e escuro (variáveis CSS)
└── app.js           monta o formulário e desenha o JSON — sem regras de treino
```

Decisões que valem registro:

- **Estado em um só lugar.** Só `usuario.pl` faz `assert`/`retract`. Todo o
  resto é puro ou apenas consulta, o que torna o sistema testável.
- **Dados, não código.** Splits, sessões, parâmetros, protocolos e
  substituições são fatos. Acrescentar uma pergunta ao questionário é
  acrescentar um fato `campo/3` — nenhuma linha de `perguntas.pl` muda.
- **Determinismo onde importa.** `split/3` corta após o primeiro casamento,
  então a dedução do split tem exatamente uma solução (há teste para isso).
- **Rastreabilidade.** `diagnostico/0` mostra, exercício por exercício, se
  ele entrou e — quando não entrou — qual filtro o barrou.

---

## O pipeline de inferência

```
15 respostas
   │
   ├─ classificação      nível, IMC, composição, recuperação, risco articular
   │
   ├─ dedução do split   dias × nível → Full Body / Upper-Lower / PPL / PHUL / …
   │
   ├─ orçamento da sessão  min(tabela P9, tempo útil ÷ custo do objetivo)
   │
   └─ para cada sessão do split:
        1. grupos musculares do dia, em ordem de prioridade
        2. filtro por lesão           (contraindicações do exercício)
        3. filtro por equipamento     (perfil de acesso)
        4. filtro por dificuldade     (nível + perfil de equipamento)
        5. filtro por condição médica (isometria, overhead, carga axial)
        6. seleção round-robin entre os grupos, teto de 4 exercícios/grupo
        7. ordenação: compostos → isoladores → core
        8. parâmetros do objetivo + bônus do foco + teto clínico de RPE
        9. regra dos 10 sets: corta séries e, no limite, exercícios
       10. aquecimento RAMP ajustado por horário e condição médica
```

### Duas restrições de tempo, e vence a mais apertada

A tabela da P9 (30min → 4 exercícios, 60min → 8, …) foi calibrada para
hipertrofia, onde cada exercício consome 6-8 minutos. Em treino de força o
descanso vai a 3-5 minutos entre 4-6 séries e o mesmo exercício custa o
dobro. O sistema cruza a tabela com um orçamento real de tempo
(`custo_exercicio/2`) e fica com o menor valor — por isso 120 minutos de
força rendem 7 exercícios, e não 14.

### Regra dos 10 sets

O documento enuncia a regra ("não mais que ~10 séries para o mesmo músculo
em uma sessão") mas os programas de exemplo dele a violam. Aqui ela é
aplicada de verdade: enquanto algum grupo estourar o teto, o motor retira
uma série do exercício mais carregado daquele grupo; quando todos já estão
no piso de 2 séries, retira o último exercício do grupo — que continua
disponível para as outras sessões da semana.

---

## Testes

```bash
./run.sh test
```

71 testes (686 sub-testes com os `forall`), cobrindo:

- **Integridade da base** — domínios válidos, ids e nomes únicos, toda
  substituição referenciando exercícios existentes.
- **Classificação** — fronteiras de IMC, limiares de gordura por sexo,
  multiplicadores de idade, precedência do BF% sobre o IMC.
- **Motor de regras** — a dedução do split é única e total para as 20
  combinações dias × nível; o número de sessões bate com os dias.
- **Filtros (segurança)** — nenhum exercício disponível contraria uma lesão
  declarada; peso corporal só libera exercícios com o próprio corpo;
  iniciante nunca recebe exercício avançado; cardiopatia elimina overhead;
  hipertensão elimina isometrias sustentadas.
- **API** — todo perfil de exemplo passa pela validação; texto vindo do
  navegador vira o tipo interno correto (`"25"` → `25`, `"78.5"` → `78.5`);
  valor fora do domínio, número fora da faixa e campo ausente viram erro em
  vez de valor implícito; o JSON serializado só contém exercícios aprovados
  pelos filtros.
- **Montagem** — propriedades verificadas para os 7 perfis de exemplo:
  uma sessão por dia, nenhuma sessão vazia, sem repetição interna, teto de
  exercícios respeitado, regra dos 10 sets respeitada, compostos antes de
  isoladores, todo exercício prescrito aprovado pelos filtros.

Os testes encontraram problemas reais durante o desenvolvimento — ver a
seção seguinte.

---

## Divergências em relação ao documento

O documento tem inconsistências internas. Onde elas apareceram, a escolha
está registrada no código:

1. **Step-up e lesão de joelho.** A tabela da Parte IV o marca como
   contraindicado para o joelho; a tabela de substituições da P11 o indica
   como alternativa segura ("step-up controlado"). Prevaleceu a regra mais
   específica: a contraindicação foi removida e a dica passou a mencionar a
   altura do degrau.

2. **Substituto de Good morning para lesão lombar.** O documento sugere
   "stiff com halteres leve", mas qualquer dobradiça de quadril com carga
   ainda solicita a lombar — e o próprio stiff está marcado como
   contraindicado para lombar. O substituto passou a ser o hip thrust.

3. **Sumo deadlift e lesão de quadril.** A Parte IV lista apenas `lombar`
   como contraindicação, mas a árvore de decisão (nível 5) manda remover o
   sumo em lesão de quadril. Foram mantidas as duas.

4. **Contagem de exercícios.** O documento fala em "86 fundamentais + 6
   variações contextuais = 92". As 86 estão transcritas fielmente; as 6
   variações (ids 87-92) cobrem a lacuna que o perfil de peso corporal
   expõe — a tabela principal deixa membros inferiores praticamente sem
   opção sem equipamento.

5. **Opções de tempo de treino.** `6_meses_a_2_anos` viraria um átomo entre
   aspas por começar com dígito. Renomeadas para `ate_6_meses`,
   `de_6m_a_2a`, `de_2a_a_5a` — mesmo significado, sem aspas na entrada.

---

## Aviso

Ferramenta **educacional**, para a disciplina de Lógica. Não substitui
médico, educador físico (CREF) ou nutricionista (CRN).
