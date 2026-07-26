%% -*- mode: prolog; coding: utf-8 -*-
%% =========================================================================
%% MÓDULO: montagem
%% Módulo 6 da arquitetura — transforma perfil + regras + filtros em um
%% programa de treino concreto.
%%
%% Estruturas produzidas:
%%   programa(SplitId, NomeDoSplit, [Sessao...])
%%   sessao_montada(Ordem, Nome, musculacao, Aquecimento, [Prescricao...])
%%   sessao_montada(Ordem, Nome, cardio, Recomendacao, [])
%%   prescricao(Nome, Grupo, Tipo, Series, Reps, RPE, Descanso, Tempo, Dica)
%% =========================================================================

:- module(montagem, [
       montar_programa/1,
       montar_sessao/4,
       selecionar_exercicios/4,
       volume_realizado/2
   ]).

:- use_module(usuario).
:- use_module(perfil).
:- use_module(regras).
:- use_module(filtros).
:- use_module(aquecimento).
:- use_module(seguranca).

%% -------------------------------------------------------------------------
%% montar_programa(-programa(SplitId, Nome, Sessoes))
%%
%% As sessões são montadas em sequência carregando o conjunto de exercícios
%% já utilizados: assim Push A e Push B recebem seleções diferentes, e a
%% variedade só se esgota quando a base filtrada acaba.
%% -------------------------------------------------------------------------

montar_programa(programa(Split, NomeSplit, Sessoes)) :-
    perfil_split(Split),
    nome_split(Split, NomeSplit),
    sessoes_do_split(Split, Modelos),
    montar_sessoes(Modelos, [], Sessoes).

montar_sessoes([], _, []).
montar_sessoes([Modelo|Resto], Usados0, [Montada|Demais]) :-
    montar_sessao(Modelo, Usados0, Montada, Usados1),
    montar_sessoes(Resto, Usados1, Demais).

%% -------------------------------------------------------------------------
%% montar_sessao(+Modelo, +Usados0, -SessaoMontada, -Usados)
%% -------------------------------------------------------------------------

%% Dia de cardio: não consome exercícios da base.
montar_sessao(sessao(Ordem, Nome, cardio, _), Usados,
              sessao_montada(Ordem, Nome, cardio, Recomendacao, []), Usados) :-
    !,
    perfil_objetivo(Objetivo),
    cardio(Objetivo, Tipo, _Freq, Duracao, _Quando),
    format(atom(Recomendacao), '~w — ~w', [Tipo, Duracao]).

%% Dia de musculação: roda o pipeline completo.
montar_sessao(sessao(Ordem, Nome, musculacao, Grupos), Usados0,
              sessao_montada(Ordem, Nome, musculacao, Aquecimento, Prescricoes),
              Usados) :-
    perfil_max_exercicios(Max),
    selecionar_exercicios(Grupos, Max, Usados0, Selecionados),
    ordenar_por_tipo(Selecionados, Ordenados),
    maplist(prescrever, Ordenados, Brutas),
    aplicar_regra_10_sets(Brutas, Prescricoes),
    aquecimento_da_sessao(Grupos, Aquecimento),
    %% Só entram em "usados" os exercícios que sobreviveram à regra dos 10
    %% sets — os descartados continuam disponíveis para as outras sessões.
    findall(N, member(prescricao(N, _, _, _, _, _, _, _, _), Prescricoes), Nomes),
    append(Usados0, Nomes, Usados).

%% -------------------------------------------------------------------------
%% selecionar_exercicios(+Grupos, +Max, +Usados, -Selecionados)
%%
%% Estratégia: round-robin sobre os grupos, na ordem de prioridade do dia.
%% Cada volta pega o próximo candidato ainda não usado de cada grupo — isso
%% garante que o primeiro grupo (o de ênfase) receba exercícios primeiro e
%% que nenhum grupo do dia fique sem representação quando houver espaço.
%% -------------------------------------------------------------------------

selecionar_exercicios(Grupos, Max, Usados, Selecionados) :-
    teto_exercicios_grupo(Cap),
    maplist(candidatos_do_grupo(Usados, Cap), Grupos, Listas0),
    exclude(==([]), Listas0, Listas),
    round_robin(Listas, Max, Selecionados0),
    completar(Selecionados0, Grupos, Max, Cap, Selecionados).

%% Candidatos do grupo: filtrados, sem os já prescritos em outras sessões e
%% truncados no teto de exercícios por grupo.
candidatos_do_grupo(Usados, Cap, Grupo, Candidatos) :-
    exercicios_disponiveis(Grupo, Todos),
    exclude(ja_usado(Usados), Todos, Livres),
    primeiros(Cap, Livres, Candidatos).

%% primeiros(+N, +Lista, -Prefixo) — prefixo de até N elementos.
primeiros(0, _, []) :- !.
primeiros(_, [], []) :- !.
primeiros(N, [H|T], [H|Resto]) :-
    N1 is N - 1,
    primeiros(N1, T, Resto).

ja_usado(Usados, ex(_, Nome, _, _, _, _, _)) :-
    memberchk(Nome, Usados).

%% round_robin(+Listas, +Max, -Selecionados)
round_robin(_, 0, []) :- !.
round_robin([], _, []) :- !.
round_robin(Listas, Max, Selecionados) :-
    retirar_cabecas(Listas, Cabecas, Caudas),
    (   Cabecas == []
    ->  Selecionados = []
    ;   length(Cabecas, N),
        (   N >= Max
        ->  length(Selecionados, Max),
            append(Selecionados, _, Cabecas)
        ;   Restante is Max - N,
            round_robin(Caudas, Restante, Demais),
            append(Cabecas, Demais, Selecionados)
        )
    ).

retirar_cabecas([], [], []).
retirar_cabecas([[]|Resto], Cabecas, Caudas) :-
    !,
    retirar_cabecas(Resto, Cabecas, Caudas).
retirar_cabecas([[H|T]|Resto], [H|Cabecas], [T|Caudas]) :-
    retirar_cabecas(Resto, Cabecas, Caudas).

%% completar(+Parcial, +Grupos, +Max, +Cap, -Final)
%% Se a base filtrada não preencheu a sessão (ex.: peso corporal + lesão),
%% reaproveita exercícios já usados em outros dias — respeitando o teto por
%% grupo já consumido nesta sessão — antes de devolver uma sessão curta.
completar(Parcial, Grupos, Max, Cap, Final) :-
    length(Parcial, N),
    (   N >= Max
    ->  Final = Parcial
    ;   Faltam is Max - N,
        findall(Nome, member(ex(_, Nome, _, _, _, _, _), Parcial), Ja),
        maplist(reserva_do_grupo(Parcial, Ja, Cap), Grupos, Listas0),
        exclude(==([]), Listas0, Listas),
        round_robin(Listas, Faltam, Extras),
        append(Parcial, Extras, Final)
    ).

reserva_do_grupo(Parcial, Ja, Cap, Grupo, Reserva) :-
    aggregate_all(count, member(ex(_, _, Grupo, _, _, _, _), Parcial), Usados),
    Restante is max(0, Cap - Usados),
    candidatos_do_grupo(Ja, Restante, Grupo, Reserva).

%% Ordem final da sessão (etapa 5 da montagem):
%%   1. compostos antes de isoladores;
%%   2. o core sempre por último — fatigar o abdômen antes dos compostos
%%      compromete a estabilização nos agachamentos e remadas.
%% A ordenação é estável: dentro de cada bloco preserva a ordem de seleção.
ordenar_por_tipo(Exercicios, Ordenados) :-
    partition(eh_core, Exercicios, Core, Principais),
    include(eh_composto, Principais, Compostos),
    exclude(eh_composto, Principais, Isoladores),
    append([Compostos, Isoladores, Core], Ordenados).

eh_composto(ex(_, _, _, composto, _, _, _)).

eh_core(ex(_, _, abdomen, _, _, _, _)).

%% -------------------------------------------------------------------------
%% prescrever(+Exercicio, -Prescricao)
%% Etapa 7 da montagem: aplica os parâmetros do objetivo, o bônus do foco
%% muscular e as restrições clínicas sobre o RPE.
%% -------------------------------------------------------------------------

prescrever(ex(_, Nome, Grupo, Tipo, _Dif, _Equip, Dica),
           prescricao(Nome, Grupo, Tipo, Series, Reps, RPE, Descanso, Tempo, Dica)) :-
    perfil_objetivo(Objetivo),
    parametros(Objetivo, params(Reps, _, _, RPEBase, _, _, Tempo)),
    ( perfil_eh_foco(Grupo) -> EhFoco = true ; EhFoco = false ),
    series_exercicio(Objetivo, Tipo, EhFoco, Series),
    descanso(Objetivo, Tipo, Descanso),
    ajustar_rpe(RPEBase, RPE).

%% Cardiopatia e artrite impõem teto de RPE (Parte XI).
ajustar_rpe(RPEBase, RPE) :-
    condicoes(Condicoes),
    findall(Teto,
            ( member(C, Condicoes), restricao_parametro(C, rpe_maximo(Teto)) ),
            Tetos),
    (   Tetos == []
    ->  RPE = RPEBase
    ;   min_list(Tetos, Menor),
        format(atom(RPE), '~w (teto)', [Menor])
    ).

%% -------------------------------------------------------------------------
%% aplicar_regra_10_sets(+Prescricoes0, -Prescricoes)
%%
%% "Regra dos 10 sets" (P8): mais de ~10 séries para o mesmo músculo em uma
%% única sessão tem rendimento decrescente. Enquanto algum grupo estourar o
%% teto, retira uma série do exercício mais carregado daquele grupo — nunca
%% descendo abaixo de 2 séries. O processo converge porque cada passo reduz
%% estritamente o total do grupo.
%% -------------------------------------------------------------------------

aplicar_regra_10_sets(Prescricoes0, Prescricoes) :-
    (   grupo_excedente(Prescricoes0, Grupo)
    ->  (   series_reduziveis(Prescricoes0, Grupo, [_|_])
        ->  reduzir_serie_do_grupo(Prescricoes0, Grupo, Prescricoes1)
        ;   %% Já no piso de 2 séries por exercício: o excesso só sai
            %% retirando o último exercício do grupo na sessão.
            remover_ultimo_do_grupo(Prescricoes0, Grupo, Prescricoes1)
        ),
        aplicar_regra_10_sets(Prescricoes1, Prescricoes)
    ;   Prescricoes = Prescricoes0
    ).

grupo_excedente(Prescricoes, Grupo) :-
    teto_series_sessao(Teto),
    member(prescricao(_, Grupo, _, _, _, _, _, _, _), Prescricoes),
    total_series_do_grupo(Prescricoes, Grupo, Total),
    Total > Teto,
    !.

remover_ultimo_do_grupo(Prescricoes0, Grupo, Prescricoes) :-
    findall(P,
            ( member(P, Prescricoes0),
              P = prescricao(_, Grupo, _, _, _, _, _, _, _)
            ),
            DoGrupo),
    last(DoGrupo, Ultimo),
    selectchk(Ultimo, Prescricoes0, Prescricoes).

total_series_do_grupo(Prescricoes, Grupo, Total) :-
    findall(S,
            member(prescricao(_, Grupo, _, S, _, _, _, _, _), Prescricoes),
            Series),
    sum_list(Series, Total).

series_reduziveis(Prescricoes, Grupo, Reduziveis) :-
    findall(S,
            ( member(prescricao(_, Grupo, _, S, _, _, _, _, _), Prescricoes),
              S > 2
            ),
            Reduziveis).

reduzir_serie_do_grupo(Prescricoes0, Grupo, Prescricoes) :-
    series_reduziveis(Prescricoes0, Grupo, Reduziveis),
    max_list(Reduziveis, Maior),
    Novo is Maior - 1,
    selectchk(prescricao(N, Grupo, T, Maior, R, RPE, D, Tp, Di),
              Prescricoes0,
              prescricao(N, Grupo, T, Novo, R, RPE, D, Tp, Di),
              Prescricoes).

%% -------------------------------------------------------------------------
%% volume_realizado(+Programa, -ListaGrupo-Series)
%% Confere o volume semanal efetivamente prescrito por grupo — é a
%% verificação que a seção 5.4 do documento faz manualmente.
%% -------------------------------------------------------------------------

volume_realizado(programa(_, _, Sessoes), Volumes) :-
    findall(Grupo-Series,
            ( member(sessao_montada(_, _, musculacao, _, Prescricoes), Sessoes),
              member(prescricao(_, Grupo, _, Series, _, _, _, _, _), Prescricoes)
            ),
            Pares),
    keysort(Pares, Ordenados),
    agrupar_soma(Ordenados, Volumes).

agrupar_soma([], []).
agrupar_soma([Grupo-S|Resto], [Grupo-Total|Demais]) :-
    mesmo_grupo(Grupo, Resto, Series, Sobra),
    sum_list([S|Series], Total),
    agrupar_soma(Sobra, Demais).

mesmo_grupo(Grupo, [Grupo-S|Resto], [S|Series], Sobra) :-
    !,
    mesmo_grupo(Grupo, Resto, Series, Sobra).
mesmo_grupo(_, Resto, [], Resto).
