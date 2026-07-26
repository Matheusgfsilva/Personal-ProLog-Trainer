%% -*- mode: prolog; coding: utf-8 -*-
%% =========================================================================
%% MÓDULO: validacao
%% Leitura robusta da entrada do usuário. Todo predicado só termina com
%% sucesso quando o valor lido é válido — entradas inválidas geram uma
%% mensagem e repetem a pergunta.
%%
%% A leitura é feita por linha (read_line_to_string/2), e não por read/1:
%% o usuário não precisa digitar aspas nem ponto final.
%% =========================================================================

:- module(validacao, [
       ler_texto/2,
       ler_numero/4,
       ler_inteiro/4,
       ler_numero_ou/5,
       ler_opcao/3,
       ler_multipla_escolha/3,
       confirmar/2
   ]).

:- use_module(library(readutil)).
:- use_module(library(yall)).
:- use_module(library(apply)).

%% -------------------------------------------------------------------------
%% Leitura básica
%% -------------------------------------------------------------------------

%% ler_linha(-Texto) — linha normalizada; lança erro em fim de entrada.
ler_linha(Texto) :-
    read_line_to_string(user_input, Bruto),
    (   Bruto == end_of_file
    ->  throw(error(entrada_encerrada, ler_linha/1))
    ;   normalize_space(string(Texto), Bruto)
    ).

erro(Formato, Args) :-
    format('   [!] '), format(Formato, Args), nl.

%% -------------------------------------------------------------------------
%% ler_texto(+Pergunta, -Atomo)
%% -------------------------------------------------------------------------

ler_texto(Pergunta, Valor) :-
    repeat,
      format('~n~w~n> ', [Pergunta]),
      ler_linha(Texto),
      (   Texto == ""
      ->  erro('Entrada vazia. Digite algo.', []), fail
      ;   atom_string(Valor, Texto), !
      ).

%% -------------------------------------------------------------------------
%% ler_numero(+Pergunta, +Min, +Max, -Numero)
%% -------------------------------------------------------------------------

ler_numero(Pergunta, Min, Max, Valor) :-
    repeat,
      format('~n~w  (~w a ~w)~n> ', [Pergunta, Min, Max]),
      ler_linha(Texto),
      (   texto_para_numero(Texto, N), N >= Min, N =< Max
      ->  Valor = N, !
      ;   erro('Informe um número entre ~w e ~w.', [Min, Max]), fail
      ).

ler_inteiro(Pergunta, Min, Max, Valor) :-
    repeat,
      format('~n~w  (~w a ~w)~n> ', [Pergunta, Min, Max]),
      ler_linha(Texto),
      (   texto_para_numero(Texto, N), integer(N), N >= Min, N =< Max
      ->  Valor = N, !
      ;   erro('Informe um número inteiro entre ~w e ~w.', [Min, Max]), fail
      ).

%% ler_numero_ou(+Pergunta, +Min, +Max, +Alternativa, -Valor)
%% Aceita um número na faixa OU o átomo Alternativa (ex.: nao_sei).
ler_numero_ou(Pergunta, Min, Max, Alt, Valor) :-
    repeat,
      format('~n~w  (~w a ~w, ou "~w")~n> ', [Pergunta, Min, Max, Alt]),
      ler_linha(Texto),
      (   texto_para_atomo(Texto, Alt)
      ->  Valor = Alt, !
      ;   texto_para_numero(Texto, N), N >= Min, N =< Max
      ->  Valor = N, !
      ;   erro('Informe um número entre ~w e ~w, ou "~w".', [Min, Max, Alt]), fail
      ).

%% Vírgula decimal é comum em pt-BR: aceitar "17,5" como 17.5.
texto_para_numero(Texto, Numero) :-
    split_string(Texto, ",", "", Partes),
    atomic_list_concat(Partes, '.', Normalizado),
    catch(atom_number(Normalizado, Numero), _, fail).

texto_para_atomo(Texto, Atomo) :-
    string_lower(Texto, Baixo),
    atom_string(Atomo, Baixo).

%% -------------------------------------------------------------------------
%% ler_opcao(+Pergunta, +Opcoes, -Escolha)
%% Aceita o número da opção ou o próprio nome.
%% -------------------------------------------------------------------------

ler_opcao(Pergunta, Opcoes, Escolha) :-
    repeat,
      format('~n~w~n', [Pergunta]),
      listar_opcoes(Opcoes),
      format('> '),
      ler_linha(Texto),
      (   interpretar_opcao(Texto, Opcoes, Valor)
      ->  Escolha = Valor, !
      ;   erro('Opção inválida. Digite o número ou o nome exato.', []), fail
      ).

listar_opcoes(Opcoes) :-
    forall(nth1(I, Opcoes, Opcao),
           format('   ~w) ~w~n', [I, Opcao])).

%% A ordem das cláusulas importa: o valor literal tem precedência sobre o
%% índice. Em uma lista como [2,3,4,5,6] digitar "4" precisa significar o
%% valor 4, e não a quarta opção (que seria 5).
interpretar_opcao(Texto, Opcoes, Valor) :-
    texto_para_numero(Texto, N),
    memberchk(N, Opcoes),
    !,
    Valor = N.
interpretar_opcao(Texto, Opcoes, Valor) :-
    string_lower(Texto, Baixo),
    atom_string(Candidato, Baixo),
    memberchk(Candidato, Opcoes),
    !,
    Valor = Candidato.
interpretar_opcao(Texto, Opcoes, Valor) :-
    texto_para_numero(Texto, N),
    integer(N),
    nth1(N, Opcoes, Valor).

%% -------------------------------------------------------------------------
%% ler_multipla_escolha(+Pergunta, +Opcoes, -Lista)
%% Aceita vários itens separados por vírgula ou espaço.
%% -------------------------------------------------------------------------

ler_multipla_escolha(Pergunta, Opcoes, Lista) :-
    repeat,
      format('~n~w  (pode marcar várias, separadas por vírgula)~n', [Pergunta]),
      listar_opcoes(Opcoes),
      format('> '),
      ler_linha(Texto),
      (   interpretar_multipla(Texto, Opcoes, Valores)
      ->  Lista = Valores, !
      ;   erro('Seleção inválida. Ex.: "2,4" ou "ombro, joelho".', []), fail
      ).

interpretar_multipla(Texto, Opcoes, Valores) :-
    Texto \== "",
    split_string(Texto, ",;", " \t", Pedacos0),
    exclude(==(""), Pedacos0, Pedacos),
    Pedacos \== [],
    maplist({Opcoes}/[P, V]>>interpretar_opcao(P, Opcoes, V), Pedacos, Bruta),
    sort(Bruta, Valores).

%% -------------------------------------------------------------------------
%% confirmar(+Pergunta, -Booleano)
%% -------------------------------------------------------------------------

confirmar(Pergunta, Resposta) :-
    repeat,
      format('~n~w (s/n)~n> ', [Pergunta]),
      ler_linha(Texto),
      string_lower(Texto, Baixo),
      (   memberchk(Baixo, ["s", "sim", "y", "yes"]) -> Resposta = true, !
      ;   memberchk(Baixo, ["n", "nao", "não", "no"]) -> Resposta = false, !
      ;   erro('Responda com "s" ou "n".', []), fail
      ).
