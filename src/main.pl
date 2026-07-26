%% -*- mode: prolog; coding: utf-8 -*-
%% =========================================================================
%% SISTEMA ESPECIALISTA DE TREINAMENTO FÍSICO — ponto de entrada
%%
%% Uso:
%%     $ swipl src/main.pl
%%     ?- iniciar.              % coleta as 15 perguntas e gera o programa
%%     ?- demo(intermediario).  % gera o programa a partir de um perfil pronto
%%     ?- ajuda.                % lista todos os comandos
%%
%% Arquitetura (um módulo por responsabilidade):
%%     usuario       fatos dinâmicos com as respostas
%%     exercicios    base de conhecimento (92 exercícios)
%%     validacao     leitura e validação de entrada
%%     perguntas     interface interativa (15 perguntas)
%%     classificacao regras puras de classificação
%%     regras        tabelas de decisão (splits, parâmetros, volume)
%%     seguranca     protocolos médicos e red flags
%%     perfil        camada derivada: respostas + regras -> conhecimento
%%     filtros       pipeline de filtragem de exercícios
%%     aquecimento   protocolo RAMP e volta à calma
%%     nutricao      framework nutricional
%%     montagem      motor de montagem do programa
%%     relatorio     exibição e exportação
%%     perfis        perfis de exemplo
%%     api           validação e serialização JSON
%%     servidor      interface web (HTTP + JSON)
%% =========================================================================

:- module(main, [
       iniciar/0,
       demo/1,
       ajuda/0,
       explicar_pergunta/1,
       diagnostico/0,
       exportar/1,
       web/0,
       web/1
   ]).

:- set_prolog_flag(encoding, utf8).

:- use_module(usuario).
:- use_module(exercicios).
:- use_module(validacao).
:- use_module(perguntas).
:- use_module(classificacao).
:- use_module(regras).
:- use_module(seguranca).
:- use_module(perfil).
:- use_module(filtros).
:- use_module(aquecimento).
:- use_module(nutricao).
:- use_module(montagem).
:- use_module(relatorio).
:- use_module(perfis).
:- use_module(servidor).

%% -------------------------------------------------------------------------
%% Interface web — sobe o servidor HTTP e abre o navegador.
%% O motor é o mesmo: o navegador só troca JSON com este processo.
%% -------------------------------------------------------------------------

web :- web(8080).

web(Porta) :-
    servidor(Porta),
    abrir_navegador.

%% -------------------------------------------------------------------------
%% iniciar/0 — fluxo completo do sistema.
%%   coletar_dados -> montar_programa -> mostrar_programa
%% -------------------------------------------------------------------------

iniciar :-
    banner,
    catch(coletar_dados, error(entrada_encerrada, _), entrada_interrompida),
    (   perfil_completo
    ->  mostrar_programa
    ;   true
    ).

entrada_interrompida :-
    format('~n~n[!] Entrada encerrada antes do fim do questionário.~n'),
    format('    O que já foi respondido permanece na base (?- revisar_perfil.).~n'),
    fail.

banner :-
    nl,
    format('===============================================================~n'),
    format('  SISTEMA ESPECIALISTA DE TREINAMENTO FÍSICO — Prolog~n'),
    format('  15 perguntas -> inferência -> programa completo~n'),
    format('===============================================================~n'),
    format('  Responda digitando o NÚMERO da opção ou o nome dela.~n').

%% -------------------------------------------------------------------------
%% ajuda/0
%% -------------------------------------------------------------------------

ajuda :-
    nl,
    format('COMANDOS DISPONÍVEIS~n~n'),
    forall(comando(Objetivo, Descricao),
           format('  ?- ~w~t~34| ~w~n', [Objetivo, Descricao])),
    nl.

comando('iniciar.',              'Questionário completo e geração do programa').
comando('demo(Perfil).',         'Gera o programa a partir de um perfil pronto').
comando('web.',                  'Sobe a interface web em http://localhost:8080').
comando('perfil_exemplo(P, _).', 'Lista os perfis de exemplo disponíveis').
comando('revisar_perfil.',       'Mostra as respostas gravadas').
comando('mostrar_programa.',     'Reimprime o programa do perfil atual').
comando('diagnostico.',          'Mostra o que cada filtro removeu e por quê').
comando('exportar(\'arq.txt\').',  'Grava o relatório em um arquivo de texto').
comando('explicar_pergunta(C).', 'Explica o raciocínio por trás de uma pergunta').
comando('coletar_campo(C).',     'Refaz uma pergunta específica').
comando('ajuda.',                'Esta lista').

explicar_pergunta(Campo) :- explicar(Campo).

diagnostico :- mostrar_diagnostico.

exportar(Arquivo) :- exportar_programa(Arquivo).

%% -------------------------------------------------------------------------
%% Perfis de exemplo — permitem rodar o sistema sem interação (útil para
%% demonstração, testes automatizados e correção do trabalho).
%% -------------------------------------------------------------------------

demo(Nome) :-
    (   perfil_exemplo(Nome, Pares)
    ->  definir_perfil(Pares),
        mostrar_programa
    ;   format('~nPerfil de exemplo desconhecido: ~w~n', [Nome]),
        format('Disponíveis:~n'),
        forall(perfil_exemplo(P, _), format('  - ~w~n', [P])),
        fail
    ).

%% -------------------------------------------------------------------------
%% Mensagem exibida ao carregar o arquivo
%% -------------------------------------------------------------------------

:- initialization(apresentar).

apresentar :-
    nl,
    format('Sistema Especialista de Treinamento Físico carregado.~n'),
    format('Digite  ?- iniciar.   para começar, ou  ?- ajuda.  para ver os comandos.~n~n').
