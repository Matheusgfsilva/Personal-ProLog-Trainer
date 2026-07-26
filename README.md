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

Nas perguntas do terminal, responda com o **número** da opção ou com o
**nome** dela. Em listas numéricas (dias, minutos) o valor literal tem
precedência: digitar `4` em "quantos dias" significa 4 dias, não a quarta
opção.

---

## Interface web

```bash
./run.sh web        # ou ./run.sh web 3000 para outra porta
```

O comando sobe um servidor HTTP em SWI-Prolog e abre o navegador. 

**A base do código é em Prolog.** O navegador não tem
nenhuma regra de treino: 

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

12 testes:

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
