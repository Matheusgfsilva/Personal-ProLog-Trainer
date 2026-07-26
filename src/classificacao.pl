%% -*- mode: prolog; coding: utf-8 -*-
%% =========================================================================
%% MÓDULO: classificacao
%% Módulo 4 da arquitetura — transforma respostas cruas em classificações.
%% Predicados puros: recebem valores, não consultam a base dinâmica.
%% =========================================================================

:- module(classificacao, [
       classificar_nivel/2,
       faixa_etaria/2,
       fator_recuperacao/2,
       intervalo_recuperacao/2,
       ajuste_volume_idade/2,
       calcular_imc/3,
       classificar_imc/2,
       limiar_bf_alto/2,
       limiar_bf_baixo/2,
       classificar_bf/3,
       risco_articular/2,
       dificuldades_permitidas/2,
       grupos_do_foco/2,
       composicao/4
   ]).

%% -------------------------------------------------------------------------
%% P7 — Nível a partir do tempo de treino consistente
%% -------------------------------------------------------------------------

classificar_nivel(nunca,          iniciante).
classificar_nivel(ate_6_meses,    iniciante).
classificar_nivel(de_6m_a_2a,     intermediario).
classificar_nivel(de_2a_a_5a,     avancado).
classificar_nivel(mais_de_5_anos, elite).

%% dificuldades_permitidas(+Nivel, -Dificuldades)
%% Iniciante não executa exercícios intermediários/avançados; avançado e
%% elite acessam o acervo completo.
dificuldades_permitidas(iniciante,     [iniciante]).
dificuldades_permitidas(intermediario, [iniciante, intermediario]).
dificuldades_permitidas(avancado,      [iniciante, intermediario, avancado]).
dificuldades_permitidas(elite,         [iniciante, intermediario, avancado]).

%% -------------------------------------------------------------------------
%% P3 — Idade
%% -------------------------------------------------------------------------

faixa_etaria(Idade, jovem)      :- Idade >= 14, Idade =< 24, !.
faixa_etaria(Idade, adulto)     :- Idade =< 35, !.
faixa_etaria(Idade, maduro)     :- Idade =< 50, !.
faixa_etaria(Idade, meia_idade) :- Idade =< 65, !.
faixa_etaria(_,     idoso).

fator_recuperacao(Idade, rapida)   :- Idade < 30, !.
fator_recuperacao(Idade, moderada) :- Idade =< 50, !.
fator_recuperacao(_,     lenta).

%% intervalo_recuperacao(+FatorRecuperacao, -HorasEntreSessoesDoMesmoMusculo)
intervalo_recuperacao(rapida,   '48h').
intervalo_recuperacao(moderada, '48-72h').
intervalo_recuperacao(lenta,    '72h ou mais').

%% ajuste_volume_idade(+Idade, -Multiplicador)
ajuste_volume_idade(Idade, 1.0) :- Idade =< 50, !.
ajuste_volume_idade(Idade, 0.8) :- Idade =< 65, !.
ajuste_volume_idade(_,     0.6).

%% -------------------------------------------------------------------------
%% P4/P5 — Peso, altura, IMC
%% -------------------------------------------------------------------------

calcular_imc(Peso, AlturaCm, IMC) :-
    AlturaM is AlturaCm / 100,
    IMC is Peso / (AlturaM * AlturaM).

classificar_imc(IMC, abaixo_peso) :- IMC < 18.5, !.
classificar_imc(IMC, normal)      :- IMC < 25,   !.
classificar_imc(IMC, sobrepeso)   :- IMC < 30,   !.
classificar_imc(_,   obesidade).

risco_articular(Peso, alto)     :- Peso > 100, !.
risco_articular(Peso, moderado) :- Peso > 80,  !.
risco_articular(_,    baixo).

%% -------------------------------------------------------------------------
%% P2/P6 — Sexo e composição corporal
%% -------------------------------------------------------------------------

limiar_bf_alto(masculino, 25).
limiar_bf_alto(feminino,  35).
limiar_bf_baixo(masculino, 10).
limiar_bf_baixo(feminino,  16).

%% classificar_bf(+Sexo, +BF, -Classe)
%% Classe: muito_baixo | otimo | normal | alto
classificar_bf(Sexo, BF, muito_baixo) :-
    limiar_bf_baixo(Sexo, Min), BF < Min, !.
classificar_bf(Sexo, BF, alto) :-
    limiar_bf_alto(Sexo, Max), BF > Max, !.
classificar_bf(masculino, BF, otimo) :- BF =< 15, !.
classificar_bf(feminino,  BF, otimo) :- BF =< 22, !.
classificar_bf(_, _, normal).

%% composicao(+Sexo, +BFouNaoSei, +IMC, -Descricao)
%% Quando o BF% é informado ele SUBSTITUI o IMC na decisão (P6).
composicao(Sexo, BF, _IMC, bf(Classe, BF)) :-
    number(BF), !,
    classificar_bf(Sexo, BF, Classe).
composicao(_, _, IMC, imc(Classe, IMC)) :-
    classificar_imc(IMC, Classe).

%% -------------------------------------------------------------------------
%% P13 — Foco muscular → grupos concretos da base de exercícios
%% -------------------------------------------------------------------------

grupos_do_foco(nenhum,  []).
grupos_do_foco(peito,   [peito]).
grupos_do_foco(costas,  [costas]).
grupos_do_foco(ombros,  [ombros]).
grupos_do_foco(pernas,  [quadriceps, posteriores]).
grupos_do_foco(gluteos, [gluteos]).
grupos_do_foco(bracos,  [biceps, triceps]).
grupos_do_foco(abdomen, [abdomen]).
