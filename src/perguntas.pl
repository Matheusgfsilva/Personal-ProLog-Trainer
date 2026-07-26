%% -*- mode: prolog; coding: utf-8 -*-
%% =========================================================================
%% MÓDULO: perguntas
%% Módulo 3 da arquitetura — interface interativa com as 15 perguntas.
%%
%% A coleta é dirigida por dados: percorre campo/3 (definido em usuario) e
%% escolhe o leitor apropriado a partir do Tipo declarado. Acrescentar uma
%% pergunta é acrescentar um fato campo/3 — nenhum código muda aqui.
%% =========================================================================

:- module(perguntas, [
       coletar_dados/0,
       coletar_campo/1,
       revisar_perfil/0,
       explicar/1,
       explicacao/2
   ]).

:- use_module(usuario).
:- use_module(validacao).

%% -------------------------------------------------------------------------
%% coletar_dados/0 — executa as 15 perguntas na ordem canônica.
%% -------------------------------------------------------------------------

coletar_dados :-
    limpar_perfil,
    forall(campo(Campo, _, _), coletar_campo(Campo)).

%% coletar_campo(+Campo) — pergunta e grava um único campo.
coletar_campo(Campo) :-
    campo(Campo, Rotulo, Tipo),
    perguntar(Tipo, Rotulo, Valor),
    definir_resposta(Campo, Valor).

perguntar(texto, Rotulo, Valor) :-
    ler_texto(Rotulo, Valor).
perguntar(inteiro(Min, Max), Rotulo, Valor) :-
    ler_inteiro(Rotulo, Min, Max, Valor).
perguntar(numero(Min, Max), Rotulo, Valor) :-
    ler_numero(Rotulo, Min, Max, Valor).
perguntar(numero_ou(Min, Max, Alt), Rotulo, Valor) :-
    ler_numero_ou(Rotulo, Min, Max, Alt, Valor).
perguntar(opcao(Opcoes), Rotulo, Valor) :-
    ler_opcao(Rotulo, Opcoes, Valor).
perguntar(multi(Opcoes), Rotulo, Valor) :-
    ler_multipla_escolha(Rotulo, Opcoes, Valor).

%% -------------------------------------------------------------------------
%% revisar_perfil/0 — mostra o que foi coletado.
%% -------------------------------------------------------------------------

revisar_perfil :-
    perfil_atual(Pares),
    format('~n--- Perfil coletado ---~n'),
    forall(member(Campo-Valor, Pares),
           format('   ~w~t~16| : ~w~n', [Campo, Valor])),
    (   campos_faltantes([])
    ->  true
    ;   campos_faltantes(Faltantes),
        format('~n   [!] Campos não respondidos: ~w~n', [Faltantes])
    ).

%% -------------------------------------------------------------------------
%% explicar(+Campo) — o "porquê" de cada pergunta (Parte II do documento).
%% Serve tanto para o usuário quanto para justificar a modelagem.
%% -------------------------------------------------------------------------

explicar(Campo) :-
    (   explicacao(Campo, Texto)
    ->  format('~n~w: ~w~n', [Campo, Texto])
    ;   format('~nSem explicação registrada para ~w.~n', [Campo])
    ).

explicacao(nome,
    'Identificação para personalizar o relatório final.').
explicacao(sexo,
    'Define os limiares de gordura corporal — diferem em ~8-10 pontos \c
     percentuais entre homens e mulheres.').
explicacao(idade,
    'Determina a velocidade de recuperação e o multiplicador de volume: \c
     acima de 50 anos o volume cai 20%, acima de 65 cai 40%.').
explicacao(peso,
    'Estima a carga articular (o joelho recebe 7-8x o peso corporal no \c
     agachamento profundo) e a necessidade proteica.').
explicacao(altura,
    'Permite calcular o IMC, usado como proxy quando o percentual de \c
     gordura não é informado.').
explicacao(bf,
    'Quando informado, substitui o IMC na decisão — é uma medida bem mais \c
     precisa da composição corporal.').
explicacao(tempo_treino,
    'Tempo de treino consistente é um proxy mais confiável do que a \c
     autopercepção de nível. Define o volume base semanal.').
explicacao(dias,
    'Fator número 1 na escolha do split: determina a frequência máxima \c
     por músculo, e treinar cada músculo 2x/semana supera 1x.').
explicacao(tempo_sessao,
    'Define o teto de exercícios por sessão — cada exercício consome de \c
     6 a 8 minutos com o descanso.').
explicacao(objetivo,
    'Define todos os parâmetros de intensidade: repetições, séries, RPE, \c
     descanso, percentual de 1RM e tempo de execução.').
explicacao(lesao,
    'Remove exercícios contraindicados e ativa a tabela de substituições.').
explicacao(condicao,
    'Ativa protocolos de segurança e pode limitar o RPE máximo permitido.').
explicacao(foco,
    'Adiciona séries semanais no grupo escolhido sem estourar o volume \c
     máximo recuperável (MRV).').
explicacao(equipamento,
    'Filtra a base de exercícios: de 86 disponíveis na academia completa \c
     a cerca de 18 no treino com peso corporal.').
explicacao(horario,
    'Ajusta a duração do aquecimento — pela manhã o corpo está mais rígido \c
     e exige 5 minutos a mais.').
