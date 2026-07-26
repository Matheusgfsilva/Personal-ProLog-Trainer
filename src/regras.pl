%% -*- mode: prolog; coding: utf-8 -*-
%% =========================================================================
%% MÓDULO: regras
%% Módulo 5 da arquitetura — o motor de regras propriamente dito.
%% Tabelas de decisão da Parte II/III do documento, expressas como fatos.
%% =========================================================================

:- module(regras, [
       split/3,
       nome_split/2,
       sessao/5,
       sessoes_do_split/2,
       parametros/2,
       series_exercicio/4,
       descanso/3,
       proporcao_composto/2,
       volume_base/2,
       volume_extra/2,
       max_exercicios/2,
       custo_exercicio/2,
       teto_series_sessao/1,
       teto_series_exercicio/1,
       teto_exercicios_grupo/1,
       periodizacao/3,
       progressao_mesociclo/4,
       cardio/5,
       tecnica_intensidade/4,
       regra_progressao/1,
       regra_estagnacao/1
   ]).

%% -------------------------------------------------------------------------
%% P8 — Seleção do split: dias disponíveis × nível
%% split(+Dias, +Nivel, -SplitId)
%%
%% Iniciantes SEMPRE começam em Full Body, independentemente dos dias:
%% precisam de alta frequência por padrão motor e não geram fadiga
%% suficiente para justificar especialização.
%% -------------------------------------------------------------------------

%% A tabela é lida de cima para baixo e o primeiro casamento vence — o corte
%% em split/3 garante que a dedução do split seja determinística.
split(Dias, Nivel, Split) :-
    regra_split(Dias, Nivel, Split),
    !.

regra_split(2, _, full_body_ab).

regra_split(3, elite, ppl).
regra_split(3, _,     full_body_abc).

regra_split(4, iniciante, full_body_abcd).
regra_split(4, elite,     phul).
regra_split(4, _,         upper_lower).

regra_split(5, iniciante,     full_body_abc_cardio).
regra_split(5, intermediario, upper_lower_full).
regra_split(5, avancado,      pplul).
regra_split(5, elite,         phat).

regra_split(6, iniciante, full_body_abc_cardio2).
regra_split(6, elite,     arnold).
regra_split(6, _,         ppl_2x).

nome_split(full_body_ab,          'Full Body A/B').
nome_split(full_body_abc,         'Full Body A/B/C').
nome_split(full_body_abcd,        'Full Body A/B/C/D').
nome_split(full_body_abc_cardio,  'Full Body 3x + Cardio 2x').
nome_split(full_body_abc_cardio2, 'Full Body 3x + Cardio 3x').
nome_split(upper_lower,           'Upper/Lower (2x por semana)').
nome_split(upper_lower_full,      'Upper/Lower + Full Body').
nome_split(ppl,                   'Push/Pull/Legs').
nome_split(ppl_2x,                'Push/Pull/Legs (2x por semana)').
nome_split(pplul,                 'PPLUL — Push/Pull/Legs/Upper/Lower').
nome_split(phul,                  'PHUL — Power Hypertrophy Upper Lower').
nome_split(phat,                  'PHAT — Power Hypertrophy Adaptive Training').
nome_split(arnold,                'Arnold Split').

%% -------------------------------------------------------------------------
%% Estrutura das sessões
%% sessao(+SplitId, +Ordem, -NomeDaSessao, -Tipo, -GruposPorPrioridade)
%%
%% Tipo: musculacao | cardio
%% A ordem dos grupos é a ordem de prioridade na montagem: o primeiro grupo
%% recebe o exercício principal do dia.
%% -------------------------------------------------------------------------

% --- Full Body ---
sessao(full_body_ab, 1, 'Dia A — Push + Quadríceps', musculacao,
       [quadriceps, peito, costas, ombros, triceps, biceps, abdomen]).
sessao(full_body_ab, 2, 'Dia B — Pull + Posteriores', musculacao,
       [posteriores, costas, peito, gluteos, ombros, panturrilha, abdomen]).

sessao(full_body_abc, 1, 'Dia A — Push + Quadríceps', musculacao,
       [quadriceps, peito, costas, ombros, triceps, biceps, abdomen]).
sessao(full_body_abc, 2, 'Dia B — Pull + Posteriores', musculacao,
       [posteriores, costas, peito, ombros, panturrilha, abdomen]).
sessao(full_body_abc, 3, 'Dia C — Ombros + Glúteos', musculacao,
       [gluteos, ombros, costas, quadriceps, peito, abdomen]).

sessao(full_body_abcd, 1, 'Dia A — Push + Quadríceps', musculacao,
       [quadriceps, peito, costas, ombros, triceps, abdomen]).
sessao(full_body_abcd, 2, 'Dia B — Pull + Posteriores', musculacao,
       [posteriores, costas, peito, biceps, panturrilha, abdomen]).
sessao(full_body_abcd, 3, 'Dia C — Ombros + Glúteos', musculacao,
       [gluteos, ombros, costas, quadriceps, abdomen]).
sessao(full_body_abcd, 4, 'Dia D — Compostos + Braços', musculacao,
       [peito, costas, quadriceps, biceps, triceps, abdomen]).

sessao(full_body_abc_cardio, 1, 'Dia A — Full Body', musculacao,
       [quadriceps, peito, costas, ombros, triceps, abdomen]).
sessao(full_body_abc_cardio, 2, 'Dia B — Cardio LISS', cardio, []).
sessao(full_body_abc_cardio, 3, 'Dia C — Full Body', musculacao,
       [posteriores, costas, peito, biceps, panturrilha, abdomen]).
sessao(full_body_abc_cardio, 4, 'Dia D — Cardio LISS', cardio, []).
sessao(full_body_abc_cardio, 5, 'Dia E — Full Body', musculacao,
       [gluteos, ombros, costas, quadriceps, abdomen]).

sessao(full_body_abc_cardio2, 1, 'Dia A — Full Body', musculacao,
       [quadriceps, peito, costas, ombros, triceps, abdomen]).
sessao(full_body_abc_cardio2, 2, 'Dia B — Cardio LISS', cardio, []).
sessao(full_body_abc_cardio2, 3, 'Dia C — Full Body', musculacao,
       [posteriores, costas, peito, biceps, panturrilha, abdomen]).
sessao(full_body_abc_cardio2, 4, 'Dia D — Cardio LISS', cardio, []).
sessao(full_body_abc_cardio2, 5, 'Dia E — Full Body', musculacao,
       [gluteos, ombros, costas, quadriceps, abdomen]).
sessao(full_body_abc_cardio2, 6, 'Dia F — Cardio LISS', cardio, []).

% --- Upper/Lower ---
sessao(upper_lower, 1, 'Upper A — Push Emphasis', musculacao,
       [peito, costas, ombros, triceps, biceps]).
sessao(upper_lower, 2, 'Lower A — Quadríceps Emphasis', musculacao,
       [quadriceps, posteriores, panturrilha, abdomen]).
sessao(upper_lower, 3, 'Upper B — Pull Emphasis', musculacao,
       [costas, peito, ombros, biceps, triceps]).
sessao(upper_lower, 4, 'Lower B — Posteriores + Glúteos', musculacao,
       [gluteos, posteriores, quadriceps, panturrilha, abdomen]).

sessao(upper_lower_full, 1, 'Upper A — Push Emphasis', musculacao,
       [peito, costas, ombros, triceps, biceps]).
sessao(upper_lower_full, 2, 'Lower A — Quadríceps Emphasis', musculacao,
       [quadriceps, posteriores, panturrilha, abdomen]).
sessao(upper_lower_full, 3, 'Upper B — Pull Emphasis', musculacao,
       [costas, peito, ombros, biceps, triceps]).
sessao(upper_lower_full, 4, 'Lower B — Posteriores + Glúteos', musculacao,
       [gluteos, posteriores, quadriceps, panturrilha, abdomen]).
sessao(upper_lower_full, 5, 'Full Body — Pontos Fracos', musculacao,
       [ombros, biceps, triceps, panturrilha, abdomen]).

% --- Push/Pull/Legs ---
sessao(ppl, 1, 'Push — Peito/Ombros/Tríceps', musculacao,
       [peito, ombros, triceps]).
sessao(ppl, 2, 'Pull — Costas/Bíceps', musculacao,
       [costas, biceps, antebraco]).
sessao(ppl, 3, 'Legs — Pernas completo', musculacao,
       [quadriceps, posteriores, gluteos, panturrilha, abdomen]).

sessao(ppl_2x, 1, 'Push A — Peito ênfase', musculacao,
       [peito, ombros, triceps]).
sessao(ppl_2x, 2, 'Pull A — Costas (largura)', musculacao,
       [costas, biceps, antebraco]).
sessao(ppl_2x, 3, 'Legs A — Quadríceps ênfase', musculacao,
       [quadriceps, posteriores, panturrilha, abdomen]).
sessao(ppl_2x, 4, 'Push B — Ombros ênfase', musculacao,
       [ombros, peito, triceps]).
sessao(ppl_2x, 5, 'Pull B — Costas (espessura)', musculacao,
       [costas, biceps, ombros]).
sessao(ppl_2x, 6, 'Legs B — Posteriores + Glúteos', musculacao,
       [gluteos, posteriores, quadriceps, panturrilha, abdomen]).

sessao(pplul, 1, 'Push — Peito/Ombros/Tríceps', musculacao,
       [peito, ombros, triceps]).
sessao(pplul, 2, 'Pull — Costas/Bíceps', musculacao,
       [costas, biceps, antebraco]).
sessao(pplul, 3, 'Legs — Pernas completo', musculacao,
       [quadriceps, posteriores, gluteos, panturrilha]).
sessao(pplul, 4, 'Upper — Superiores (volume)', musculacao,
       [costas, peito, ombros, biceps, triceps]).
sessao(pplul, 5, 'Lower — Inferiores (volume)', musculacao,
       [gluteos, posteriores, quadriceps, panturrilha, abdomen]).

% --- PHUL / PHAT / Arnold (elite) ---
sessao(phul, 1, 'Upper Power — Força superiores', musculacao,
       [peito, costas, ombros, triceps]).
sessao(phul, 2, 'Lower Power — Força inferiores', musculacao,
       [quadriceps, posteriores, gluteos, panturrilha]).
sessao(phul, 3, 'Upper Hipertrofia', musculacao,
       [peito, costas, ombros, biceps, triceps]).
sessao(phul, 4, 'Lower Hipertrofia', musculacao,
       [quadriceps, posteriores, gluteos, panturrilha, abdomen]).

sessao(phat, 1, 'Upper Power', musculacao,
       [costas, peito, ombros, triceps]).
sessao(phat, 2, 'Lower Power', musculacao,
       [quadriceps, posteriores, gluteos]).
sessao(phat, 3, 'Costas + Ombros (hipertrofia)', musculacao,
       [costas, ombros, antebraco]).
sessao(phat, 4, 'Inferiores (hipertrofia)', musculacao,
       [quadriceps, posteriores, gluteos, panturrilha]).
sessao(phat, 5, 'Peito + Braços (hipertrofia)', musculacao,
       [peito, biceps, triceps, abdomen]).

sessao(arnold, 1, 'Peito + Costas A', musculacao,
       [peito, costas, abdomen]).
sessao(arnold, 2, 'Ombros + Braços A', musculacao,
       [ombros, biceps, triceps, antebraco]).
sessao(arnold, 3, 'Pernas A', musculacao,
       [quadriceps, posteriores, panturrilha]).
sessao(arnold, 4, 'Peito + Costas B', musculacao,
       [costas, peito, abdomen]).
sessao(arnold, 5, 'Ombros + Braços B', musculacao,
       [ombros, triceps, biceps, antebraco]).
sessao(arnold, 6, 'Pernas B', musculacao,
       [gluteos, posteriores, quadriceps, panturrilha]).

%% sessoes_do_split(+SplitId, -ListaOrdenada)
%% Cada elemento: sessao(Ordem, Nome, Tipo, Grupos)
sessoes_do_split(Split, Sessoes) :-
    findall(Ordem-sessao(Ordem, Nome, Tipo, Grupos),
            sessao(Split, Ordem, Nome, Tipo, Grupos),
            Pares),
    keysort(Pares, Ordenados),
    pairs_values(Ordenados, Sessoes).

%% -------------------------------------------------------------------------
%% P10 — Parâmetros de intensidade por objetivo
%% parametros(+Objetivo, -params(Reps, SeriesMin, SeriesMax, RPE, RIR,
%%                               Percent1RM, Tempo))
%% -------------------------------------------------------------------------

parametros(hipertrofia,   params('6-12',  3, 4, '7-8',  '2-3', '65-85%',  '3-1-2')).
parametros(forca,         params('1-5',   4, 6, '9-10', '0-1', '85-100%', '1-1-X')).
parametros(emagrecimento, params('8-15',  3, 4, '7-8',  '2-3', '60-75%',  '2-0-2')).
parametros(resistencia,   params('15-25', 2, 3, '6-7',  '3-5', '40-60%',  '2-0-1')).
parametros(saude_geral,   params('8-15',  2, 3, '6-7',  '3-5', '60-75%',  '2-1-2')).

%% descanso(+Objetivo, +TipoDeExercicio, -Descanso)
descanso(hipertrofia,   composto, '2-3min').
descanso(hipertrofia,   isolador, '60-90s').
descanso(forca,         composto, '3-5min').
descanso(forca,         isolador, '2-3min').
descanso(emagrecimento, composto, '1-2min').
descanso(emagrecimento, isolador, '45-60s').
descanso(resistencia,   composto, '30-60s').
descanso(resistencia,   isolador, '20-30s').
descanso(saude_geral,   composto, '1-2min').
descanso(saude_geral,   isolador, '60-90s').

%% proporcao_composto(+Objetivo, -PercentualDeCompostos)
proporcao_composto(hipertrofia,   60).
proporcao_composto(forca,         80).
proporcao_composto(emagrecimento, 60).
proporcao_composto(resistencia,   50).
proporcao_composto(saude_geral,   70).

%% series_exercicio(+Objetivo, +Tipo, +EhFoco, -Series)
%% Compostos recebem o limite superior da faixa; isoladores, o inferior.
%% O grupo em foco ganha uma série extra por exercício (P13).
series_exercicio(Objetivo, Tipo, EhFoco, Series) :-
    parametros(Objetivo, params(_, Min, Max, _, _, _, _)),
    ( Tipo == composto -> Base = Max ; Base = Min ),
    ( EhFoco == true   -> Bruto is Base + 1 ; Bruto = Base ),
    teto_series_exercicio(Teto),
    Series is min(Bruto, Teto).

%% -------------------------------------------------------------------------
%% P7/P13 — Volume semanal
%% -------------------------------------------------------------------------

volume_base(iniciante,     10).
volume_base(intermediario, 14).
volume_base(avancado,      17).
volume_base(elite,         20).

volume_extra(peito,   4).
volume_extra(costas,  4).
volume_extra(ombros,  3).
volume_extra(pernas,  4).
volume_extra(gluteos, 4).
volume_extra(bracos,  3).
volume_extra(abdomen, 3).
volume_extra(nenhum,  0).

%% -------------------------------------------------------------------------
%% P9 — Teto de exercícios por sessão, derivado do tempo disponível
%% -------------------------------------------------------------------------

max_exercicios(30,  4).
max_exercicios(45,  6).
max_exercicios(60,  8).
max_exercicios(75,  9).
max_exercicios(90,  11).
max_exercicios(120, 14).

%% custo_exercicio(+Objetivo, -Minutos)
%% A tabela acima foi calibrada para hipertrofia (6-8 min por exercício).
%% Em treino de força o descanso vai a 3-5min entre 4-6 séries: o mesmo
%% exercício custa o dobro. O motor cruza as duas restrições e fica com a
%% mais apertada — por isso 120min de força rendem menos exercícios que
%% 120min de hipertrofia, embora a tabela de tempo seja a mesma.
custo_exercicio(hipertrofia,   7).
custo_exercicio(forca,        14).
custo_exercicio(emagrecimento, 5).
custo_exercicio(resistencia,   4).
custo_exercicio(saude_geral,   6).

%% teto_series_sessao(-N)
%% "Regra dos 10 sets": acima de ~10 séries para o mesmo músculo em uma
%% única sessão o rendimento por série cai (P8).
teto_series_sessao(10).

%% teto_series_exercicio(-N) — limite superior por exercício isolado.
teto_series_exercicio(6).

%% teto_exercicios_grupo(-N)
%% Consequência prática do teto acima: com no máximo 10 séries por músculo
%% na sessão, espalhar o trabalho por muitos exercícios obrigaria a cortar
%% para 2 séries cada — pior estímulo. Quatro exercícios por grupo é o
%% ponto em que ainda cabem 2-3 séries produtivas em cada um.
teto_exercicios_grupo(4).

%% -------------------------------------------------------------------------
%% Parte VII — Periodização
%% periodizacao(+Nivel, -FrequenciaDeDeload, -Estrategia)
%% -------------------------------------------------------------------------

periodizacao(iniciante,     'a cada 8 semanas',
             'Reduzir o volume em 50% mantendo a carga').
periodizacao(intermediario, 'a cada 4-6 semanas',
             'Reduzir o volume em 50% mantendo a carga').
periodizacao(avancado,      'a cada 3-4 semanas',
             'Reduzir o volume em 50% e a carga em 10%').
periodizacao(elite,         'ao fim de cada mesociclo',
             'Deload programado na transição entre blocos').

%% progressao_mesociclo(+Semana, -RPE, -PercentualDeVolume, -Estrategia)
progressao_mesociclo(1, 'RPE 7 (3 RIR)',     100,
                     'Introdutória — foco em técnica e controle').
progressao_mesociclo(2, 'RPE 8 (2 RIR)',     100,
                     'Aumento de intensidade mantendo séries e repetições').
progressao_mesociclo(3, 'RPE 8-9 (1-2 RIR)', 105,
                     'Overreaching planejado: +1 série nos compostos principais').
progressao_mesociclo(4, 'RPE 5-6 (4-5 RIR)',  50,
                     'DELOAD — manter a carga e cortar metade das séries').

regra_progressao(
  'Se completou todas as repetições no limite superior da faixa com RPE =< 8, \c
   aumente 2.5kg (superiores) ou 5kg (inferiores) e volte ao limite inferior.').
regra_estagnacao(
  'Se não progrediu por 2 semanas consecutivas, aplique um deload imediato \c
   de 1 semana e retome com 90% da carga anterior.').

%% -------------------------------------------------------------------------
%% Parte X — Cardio integrado
%% cardio(+Objetivo, -Tipo, -Frequencia, -Duracao, -Quando)
%% -------------------------------------------------------------------------

cardio(hipertrofia, 'LISS (caminhada ou bike leve)', '2-3x/semana', '20-30min',
       'Após a musculação ou em dias off').
cardio(forca, 'LISS leve', '1-2x/semana', '15-20min',
       'Apenas em dias off').
cardio(emagrecimento, 'LISS + HIIT', '3-5x/semana', '30-45min',
       'HIIT em dias off; LISS no pós-treino').
cardio(resistencia, 'LISS moderado + intervalado', '3-4x/semana', '30-40min',
       'Distribuído ao longo da semana').
cardio(saude_geral, 'LISS moderado', '3-5x/semana', '30min',
       'A qualquer momento do dia').

%% -------------------------------------------------------------------------
%% Parte VIII — Técnicas avançadas (apenas intermediário+)
%% tecnica_intensidade(-Nome, -Como, -Quando, -Exemplo)
%% -------------------------------------------------------------------------

tecnica_intensidade('Drop Set',
    'Falha, reduzir 20-30% da carga e continuar até nova falha',
    'No último isolador do treino',
    'Elevação lateral: 12kg até a falha, 8kg até a falha, 5kg até a falha').
tecnica_intensidade('Rest-Pause',
    'Falha, 15-20s de descanso, mais repetições, repetir',
    'Na última série de um composto',
    'Supino: 8 reps até a falha, 15s, +3 reps, 15s, +2 reps').
tecnica_intensidade('Myo-Reps',
    'Série ativadora de 12-15 reps e mini-séries de 3-5 reps com 10-15s',
    'Quando o tempo é limitado',
    'Rosca: 12 reps, 10s, 4 reps, 10s, 3 reps, 10s, 3 reps').
tecnica_intensidade('Superset Agonista',
    'Dois exercícios do mesmo músculo sem descanso',
    'Para elevar o estresse metabólico',
    'Supino reto seguido de flexão de braços').
tecnica_intensidade('Superset Antagonista',
    'Dois exercícios de músculos opostos sem descanso',
    'Para economizar tempo de sessão',
    'Rosca bíceps seguida de tríceps corda').
tecnica_intensidade('Excêntrica lenta',
    'Fase negativa de 4-5 segundos',
    'Para estimular dano muscular controlado',
    'Agachamento: descer em 5s e subir em 1s').
tecnica_intensidade('Pausa no ponto crítico',
    'Pausar 2-3s no ponto mais difícil do movimento',
    'Para eliminar momentum e aumentar a tensão',
    'Supino: pausar 2s com a barra no peito').
