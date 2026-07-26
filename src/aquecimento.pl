%% -*- mode: prolog; coding: utf-8 -*-
%% =========================================================================
%% MÓDULO: aquecimento
%% Parte VI — protocolo RAMP (Raise, Activate, Mobilize, Potentiate),
%% volta à calma e alongamentos. A duração é ajustada pelo horário do
%% treino (P15) e por condições médicas (asma, artrite).
%% =========================================================================

:- module(aquecimento, [
       aquecimento_da_sessao/2,
       duracao_aquecimento/1,
       cooldown/1,
       alongamento/2
   ]).

:- use_module(usuario).
:- use_module(seguranca).
:- use_module(exercicios).

%% -------------------------------------------------------------------------
%% ramp(?Segmento, ?Fase, ?Descricao, ?MinutosBase)
%% Segmento: upper | lower
%% -------------------------------------------------------------------------

ramp(upper, 'RAISE',      'Caminhada rápida ou bike leve', 4).
ramp(upper, 'ACTIVATE',   'Band pull-apart 2x15 + rotação externa com elástico 2x12', 3).
ramp(upper, 'MOBILIZE',   'Círculos de braço 15/direção + abertura de peito na parede 30s/lado', 2).
ramp(upper, 'POTENTIATE', '1ª série do exercício principal a 50% (12 reps) + 1 série a 75% (8 reps)', 3).

ramp(lower, 'RAISE',      'Bike ou caminhada inclinada', 4).
ramp(lower, 'ACTIVATE',   'Glute bridge 2x12 + clamshell com elástico 2x12', 3).
ramp(lower, 'MOBILIZE',   'Balanço de pernas 15/perna + agachamento livre sem carga 10 reps', 3).
ramp(lower, 'POTENTIATE', '1ª série do exercício principal a 50% (12 reps) + 1 série a 75% (8 reps)', 4).

%% -------------------------------------------------------------------------
%% aquecimento_da_sessao(+GruposDaSessao, -aquecimento(Segmento, Fases, Total))
%% Fases: lista de fase(Nome, Descricao, Minutos)
%% -------------------------------------------------------------------------

aquecimento_da_sessao(Grupos, aquecimento(Segmento, Fases, Total)) :-
    segmento(Grupos, Segmento),
    minutos_extras(Extras),
    findall(fase(Fase, Desc, Minutos),
            ( ramp(Segmento, Fase, Desc, Base),
              Minutos is Base
            ),
            Base0),
    distribuir_extras(Base0, Extras, Fases),
    somar_minutos(Fases, Total).

%% Uma sessão é "lower" quando o grupo prioritário é de membro inferior.
segmento([Grupo|_], lower) :-
    grupo_de_membro_inferior(Grupo),
    !.
segmento(_, upper).

%% Minutos adicionais: manhã (corpo rígido) + condições médicas.
minutos_extras(Extras) :-
    ( resposta(horario, manha) -> Horario = 5 ; Horario = 0 ),
    condicoes(Condicoes),
    findall(M, ( member(C, Condicoes), ajuste_aquecimento_condicao(C, M) ), Ms),
    sum_list(Ms, PorCondicao),
    Extras is Horario + PorCondicao.

%% Os minutos extras entram nas fases de mobilidade e ativação, que são as
%% que de fato preparam o tecido — não na potencialização.
distribuir_extras(Fases, 0, Fases) :- !.
distribuir_extras(Fases0, Extras, Fases) :-
    Metade is Extras // 2,
    Resto is Extras - Metade,
    maplist(acrescentar_extra(Metade, Resto), Fases0, Fases).

acrescentar_extra(Extra, _, fase('ACTIVATE', D, M0), fase('ACTIVATE', D, M)) :-
    !, M is M0 + Extra.
acrescentar_extra(_, Extra, fase('MOBILIZE', D, M0), fase('MOBILIZE', D, M)) :-
    !, M is M0 + Extra.
acrescentar_extra(_, _, Fase, Fase).

somar_minutos(Fases, Total) :-
    findall(M, member(fase(_, _, M), Fases), Ms),
    sum_list(Ms, Total).

duracao_aquecimento(Total) :-
    aquecimento_da_sessao([peito], aquecimento(_, _, Total)).

%% -------------------------------------------------------------------------
%% Volta à calma (6.2)
%% -------------------------------------------------------------------------

cooldown([ etapa('Cardio leve', 'Caminhada lenta ou bike sem resistência', '2-3min'),
           etapa('Alongamento estático', 'Alongar os músculos treinados', '30s por grupo')
         ]).

alongamento(peito,       'Alongamento na porta — braço no batente e girar o corpo').
alongamento(costas,      'Suspensão passiva na barra fixa por 30s').
alongamento(ombros,      'Braço cruzado à frente do corpo, 30s por lado').
alongamento(quadriceps,  'Em pé, puxar o calcanhar até o glúteo, 30s por perna').
alongamento(posteriores, 'Perna reta apoiada no step, inclinar o tronco, 30s por perna').
alongamento(gluteos,     'Deitado, cruzar o tornozelo no joelho oposto e puxar, 30s por lado').
alongamento(biceps,      'Braço estendido contra a parede, girar o tronco, 30s por lado').
alongamento(triceps,     'Cotovelo acima da cabeça, puxar com a mão oposta, 30s por lado').
alongamento(abdomen,     'Posição da cobra (sphinx) por 30s').
alongamento(panturrilha, 'Apoio na parede com a perna estendida atrás, 30s por perna').
alongamento(antebraco,   'Mão estendida, puxar os dedos para trás, 20s por lado').
