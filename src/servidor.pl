%% -*- mode: prolog; coding: utf-8 -*-
%% =========================================================================
%% MÓDULO: servidor
%% Servidor HTTP que expõe o sistema especialista para o navegador.
%%
%%     ?- servidor.          % sobe em http://localhost:8080
%%     ?- servidor(3000).    % porta alternativa
%%     ?- parar_servidor.
%%
%% O motor de inferência é exatamente o mesmo da linha de comando: este
%% módulo só recebe JSON, chama montar_programa/1 e devolve JSON. Nenhuma
%% regra de treino foi reescrita em JavaScript.
%% =========================================================================

:- module(servidor, [
       servidor/0,
       servidor/1,
       parar_servidor/0,
       abrir_navegador/0
   ]).

:- use_module(library(http/thread_httpd)).
:- use_module(library(http/http_dispatch)).
:- use_module(library(http/http_json)).
:- use_module(library(http/http_files)).
:- use_module(library(http/http_header)).
:- use_module(library(http/http_parameters)).
:- use_module(library(process)).

:- use_module(usuario).
:- use_module(api).

:- dynamic diretorio_web/1.
:- dynamic porta_ativa/1.

%% O diretório web/ é resolvido em tempo de carga, relativo a este arquivo,
%% para que o servidor funcione a partir de qualquer diretório de trabalho.
:- prolog_load_context(directory, Dir),
   atomic_list_concat([Dir, '/../web'], Caminho),
   absolute_file_name(Caminho, Absoluto),
   assertz(diretorio_web(Absoluto)).

%% -------------------------------------------------------------------------
%% Rotas
%% -------------------------------------------------------------------------

:- http_handler(root(.),                 rota_inicio,     []).
:- http_handler(root('api/metadados'),   rota_metadados,  [method(get)]).
:- http_handler(root('api/exemplo'),     rota_exemplo,    [method(get)]).
:- http_handler(root('api/programa'),    rota_programa,   [method(post)]).
:- http_handler(root(estatico),          rota_estatico,   [prefix]).

rota_inicio(Request) :-
    diretorio_web(Dir),
    atomic_list_concat([Dir, '/index.html'], Arquivo),
    http_reply_file(Arquivo, [unsafe(true)], Request).

%% Serve web/ sob /estatico/. O caminho pedido é validado explicitamente:
%% só nomes simples, sem separadores nem "..", para que a rota não possa
%% ser usada para ler arquivos fora do diretório da interface.
rota_estatico(Request) :-
    memberchk(path_info(Caminho), Request),
    nome_de_arquivo_seguro(Caminho, Nome),
    diretorio_web(Dir),
    atomic_list_concat([Dir, '/', Nome], Arquivo),
    exists_file(Arquivo),
    !,
    http_reply_file(Arquivo, [unsafe(true)], Request).
rota_estatico(_Request) :-
    throw(http_reply(not_found('/estatico'))).

nome_de_arquivo_seguro(Caminho, Nome) :-
    atom_concat('/', Nome, Caminho),
    Nome \== '',
    \+ sub_atom(Nome, _, _, _, '..'),
    \+ sub_atom(Nome, _, _, _, '/').

rota_metadados(_Request) :-
    metadados_json(Json),
    reply_json_dict(Json).

rota_exemplo(Request) :-
    http_parameters(Request, [nome(Nome, [atom])]),
    (   exemplo_json(Nome, Respostas)
    ->  reply_json_dict(Respostas)
    ;   reply_json_dict(_{erro: 'Perfil de exemplo desconhecido'},
                        [status(404)])
    ).

%% POST /api/programa
%% Corpo: { "respostas": { "nome": "...", "sexo": "masculino", ... } }
%%
%% Cada requisição roda em sua própria thread e monta o seu próprio perfil
%% (resposta/2 é thread_local), então requisições simultâneas não se
%% atrapalham. O limpar_perfil final evita herdar estado se a thread do
%% pool for reaproveitada.
rota_programa(Request) :-
    http_read_json_dict(Request, Corpo, [value_string_as(atom)]),
    (   get_dict(respostas, Corpo, Respostas)
    ->  true
    ;   Respostas = Corpo
    ),
    setup_call_cleanup(
        true,
        responder_programa(Respostas),
        limpar_perfil).

responder_programa(Respostas) :-
    respostas_validas(Respostas, Pares, Erros),
    (   Erros \== []
    ->  reply_json_dict(_{erro: 'Respostas inválidas', detalhes: Erros},
                        [status(400)])
    ;   definir_perfil(Pares),
        (   catch(programa_json(Json), Erro, (registrar_erro(Erro), fail))
        ->  reply_json_dict(Json)
        ;   reply_json_dict(_{erro: 'Não foi possível deduzir um programa \c
                                     para esta combinação de respostas'},
                            [status(500)])
        )
    ).

registrar_erro(Erro) :-
    format(user_error, '[servidor] falha ao montar programa: ~p~n', [Erro]).

%% -------------------------------------------------------------------------
%% Ciclo de vida
%% -------------------------------------------------------------------------

servidor :-
    servidor(8080).

servidor(Porta) :-
    (   porta_ativa(Porta)
    ->  format('Servidor já está no ar em http://localhost:~w~n', [Porta])
    ;   http_server(http_dispatch, [port(Porta)]),
        assertz(porta_ativa(Porta)),
        nl,
        format('  Sistema Especialista de Treinamento Físico~n'),
        format('  Interface web no ar: http://localhost:~w~n', [Porta]),
        format('  Para encerrar: ?- parar_servidor.  (ou Ctrl+C)~n~n')
    ).

parar_servidor :-
    forall(retract(porta_ativa(Porta)),
           ( http_stop_server(Porta, []),
             format('Servidor da porta ~w encerrado.~n', [Porta]) )).

%% Abre o navegador padrão na página do sistema (macOS, Linux e Windows).
abrir_navegador :-
    (   porta_ativa(Porta) -> true ; Porta = 8080 ),
    format(atom(URL), 'http://localhost:~w', [Porta]),
    (   current_prolog_flag(apple, true)  -> Programa = open
    ;   current_prolog_flag(windows, true) -> Programa = start
    ;   Programa = 'xdg-open'
    ),
    catch(process_create(path(Programa), [URL], [detached(true)]), _, true).
