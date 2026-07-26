%% -*- mode: prolog; coding: utf-8 -*-
%% =========================================================================
%% MÓDULO: filtros
%% Etapas 2 a 5 do pipeline de montagem: dado um grupo muscular, devolve os
%% exercícios que o usuário PODE executar, já ordenados por prioridade.
%%
%% Pipeline (cada etapa só remove candidatos, nunca adiciona):
%%   1. selecionar por grupo muscular
%%   2. filtrar por lesão            (contraindicações do próprio exercício)
%%   3. filtrar por equipamento      (P14)
%%   4. filtrar por dificuldade      (nível do usuário + perfil de equipamento)
%%   5. filtrar por condição médica  (Parte XI)
%%   6. ordenar: compostos primeiro, depois preferências clínicas, depois Id
%% =========================================================================

:- module(filtros, [
       exercicios_disponiveis/2,
       exercicio_permitido/1,
       exercicios_removidos/2,
       substituicoes_sugeridas/1,
       cobertura_da_base/2
   ]).

:- use_module(usuario).
:- use_module(perfil).
:- use_module(exercicios).
:- use_module(seguranca).

%% -------------------------------------------------------------------------
%% exercicios_disponiveis(+Grupo, -Candidatos)
%% Candidatos: lista de ex(Id, Nome, Grupo, Tipo, Dificuldade, Equip, Dica)
%% -------------------------------------------------------------------------

exercicios_disponiveis(Grupo, Candidatos) :-
    findall(Chave-ex(Id, Nome, Grupo, Tipo, Dif, Equip, Dica),
            ( exercicio(Id, Nome, Grupo, _Sec, Tipo, Dif, Equip, CI, Dica),
              passa_filtros(Nome, Dif, Equip, CI),
              chave_ordenacao(Tipo, Equip, Id, Chave)
            ),
            Pares),
    keysort(Pares, Ordenados),
    pairs_values(Ordenados, Candidatos).

%% exercicio_permitido(+Nome) — teste pontual, usado nos testes e no relatório.
exercicio_permitido(Nome) :-
    exercicio(_, Nome, _, _, _, Dif, Equip, CI, _),
    passa_filtros(Nome, Dif, Equip, CI),
    !.

%% -------------------------------------------------------------------------
%% Etapas do pipeline
%% -------------------------------------------------------------------------

passa_filtros(Nome, Dif, Equip, CI) :-
    filtro_lesao(CI),
    filtro_equipamento(Equip),
    filtro_dificuldade(Dif),
    filtro_condicao(Nome).

%% 2. Nenhuma contraindicação do exercício pode coincidir com uma lesão.
filtro_lesao(Contraindicacoes) :-
    lesoes(Lesoes),
    \+ ( member(L, Lesoes), memberchk(L, Contraindicacoes) ).

%% 3. O equipamento precisa estar liberado pelo perfil de acesso.
filtro_equipamento(Equip) :-
    perfil_equipamentos(Liberados),
    memberchk(Equip, Liberados).

%% 4. A dificuldade precisa caber no nível do usuário E no perfil de
%%    equipamento (casa básico não comporta exercícios avançados).
filtro_dificuldade(Dif) :-
    perfil_dificuldades(PorNivel),
    memberchk(Dif, PorNivel),
    resposta(equipamento, PerfilEquip),
    dificuldade_maxima_equipamento(PerfilEquip, PorEquip),
    memberchk(Dif, PorEquip).

%% 5. Nenhuma condição médica declarada pode contraindicar o exercício.
filtro_condicao(Nome) :-
    condicoes(Condicoes),
    \+ ( member(C, Condicoes), contraindicado_por_condicao(C, Nome) ).

%% -------------------------------------------------------------------------
%% 6. Ordenação
%%    chave(TipoRank, PreferenciaRank, Id)
%%    - compostos antes de isoladores (etapa 5 da montagem)
%%    - equipamento preferido pela condição clínica vem antes
%%    - Id como desempate torna a saída determinística
%% -------------------------------------------------------------------------

chave_ordenacao(Tipo, Equip, Id, chave(TipoRank, PrefRank, Id)) :-
    ( Tipo == composto -> TipoRank = 0 ; TipoRank = 1 ),
    ( equipamento_preferido(Equip) -> PrefRank = 0 ; PrefRank = 1 ).

equipamento_preferido(Equip) :-
    condicoes(Condicoes),
    member(C, Condicoes),
    preferencia_por_condicao(C, Equip),
    !.

%% -------------------------------------------------------------------------
%% Rastreabilidade — o que foi retirado e por quê
%% -------------------------------------------------------------------------

%% exercicios_removidos(+Grupo, -Removidos)
%% Removidos: lista de removido(Nome, Motivo)
exercicios_removidos(Grupo, Removidos) :-
    findall(removido(Nome, Motivo),
            ( exercicio(_, Nome, Grupo, _, _, Dif, Equip, CI, _),
              motivo_remocao(Nome, Dif, Equip, CI, Motivo)
            ),
            Removidos).

motivo_remocao(_, _, _, CI, lesao(L)) :-
    lesoes(Lesoes),
    member(L, Lesoes),
    memberchk(L, CI),
    !.
motivo_remocao(_, _, Equip, _, equipamento(Equip)) :-
    \+ filtro_equipamento(Equip),
    !.
motivo_remocao(_, Dif, _, _, dificuldade(Dif)) :-
    \+ filtro_dificuldade(Dif),
    !.
motivo_remocao(Nome, _, _, _, condicao(C)) :-
    condicoes(Condicoes),
    member(C, Condicoes),
    contraindicado_por_condicao(C, Nome),
    !.

%% substituicoes_sugeridas(-Lista)
%% Para cada exercício barrado por lesão, oferece o substituto documentado
%% na Parte II (P11) — desde que o substituto também esteja disponível.
substituicoes_sugeridas(Lista) :-
    lesoes(Lesoes),
    findall(troca(Lesao, Proibido, Substituto, Motivo),
            ( member(Lesao, Lesoes),
              substituicao(Lesao, Proibido, Substituto, Motivo),
              \+ exercicio_permitido(Proibido),
              exercicio_permitido(Substituto)
            ),
            Bruta),
    sort(Bruta, Lista).

%% cobertura_da_base(-Disponiveis, -Total)
%% Quantos exercícios da base sobreviveram a todos os filtros.
cobertura_da_base(Disponiveis, Total) :-
    total_exercicios(Total),
    aggregate_all(count,
                  ( exercicio(_, Nome, _, _, _, _, _, _, _),
                    exercicio_permitido(Nome)
                  ),
                  Disponiveis).
