%% -*- mode: prolog; coding: utf-8 -*-
%% =========================================================================
%% MÓDULO: usuario
%% Fatos dinâmicos com as respostas do usuário (Módulo 1 da arquitetura).
%%
%% Toda a base de trabalho é um conjunto de fatos resposta(Campo, Valor).
%% Nenhum outro módulo faz assert/retract — o estado vive somente aqui.
%% =========================================================================

:- module(usuario, [
       resposta/2,
       definir_resposta/2,
       definir_perfil/1,
       limpar_perfil/0,
       perfil_atual/1,
       perfil_completo/0,
       campos_faltantes/1,
       campo/3,
       opcoes_validas/2,
       lesoes/1,
       condicoes/1
   ]).

%% O estado é thread-local: no modo CLI existe uma única thread e nada muda,
%% mas sob o servidor HTTP cada requisição roda em sua própria thread e
%% precisa do seu próprio perfil. Sem isso, dois usuários simultâneos
%% sobrescreveriam as respostas um do outro.
:- thread_local resposta/2.

%% -------------------------------------------------------------------------
%% campo(?Nome, ?Rotulo, ?Tipo)
%% Metadados dos 15 campos coletados. O Tipo dirige a validação.
%%   texto            — string livre
%%   inteiro(Min,Max) — número inteiro em faixa
%%   numero(Min,Max)  — número real em faixa
%%   numero_ou(Min,Max,Alt) — número em faixa ou o átomo Alt
%%   opcao(Lista)     — escolha única
%%   multi(Lista)     — escolha múltipla (lista de átomos)
%% -------------------------------------------------------------------------

campo(nome,          'Qual o seu nome?',                                    texto).
campo(sexo,          'Sexo biológico?',                                     opcao([masculino, feminino])).
campo(idade,         'Qual a sua idade?',                                   inteiro(14, 99)).
campo(peso,          'Qual o seu peso em kg?',                              numero(30, 250)).
campo(altura,        'Qual a sua altura em cm?',                            inteiro(120, 230)).
campo(bf,            'Sabe seu percentual de gordura corporal?',            numero_ou(3, 60, nao_sei)).
campo(tempo_treino,  'Há quanto tempo treina musculação com regularidade?', opcao([nunca, ate_6_meses, de_6m_a_2a, de_2a_a_5a, mais_de_5_anos])).
campo(dias,          'Quantos dias por semana você pode treinar?',          opcao([2, 3, 4, 5, 6])).
campo(tempo_sessao,  'Quanto tempo disponível por sessão (minutos)?',       opcao([30, 45, 60, 75, 90, 120])).
campo(objetivo,      'Qual seu objetivo principal?',                        opcao([hipertrofia, forca, emagrecimento, resistencia, saude_geral])).
campo(lesao,         'Possui alguma lesão ou dor articular?',               multi([nenhuma, ombro, joelho, lombar, quadril, cotovelo, punho])).
campo(condicao,      'Possui alguma condição médica diagnosticada?',        multi([nenhuma, hipertensao, diabetes_tipo2, cardiopatia, asma, artrite])).
campo(foco,          'Deseja dar ênfase em algum grupo muscular?',          opcao([nenhum, peito, costas, ombros, pernas, gluteos, bracos, abdomen])).
campo(equipamento,   'Quais equipamentos você tem acesso?',                 opcao([academia_completa, casa_com_halteres, casa_basico, peso_corporal])).
campo(horario,       'Em que horário costuma treinar?',                     opcao([manha, tarde, noite])).

%% opcoes_validas(?Campo, -Opcoes) — extrai o domínio de um campo enumerado.
opcoes_validas(Campo, Opcoes) :-
    campo(Campo, _, Tipo),
    (   Tipo = opcao(Opcoes)
    ;   Tipo = multi(Opcoes)
    ),
    !.

%% -------------------------------------------------------------------------
%% Manipulação do perfil
%% -------------------------------------------------------------------------

%% definir_resposta(+Campo, +Valor) — grava (substituindo) uma resposta.
definir_resposta(Campo, Valor) :-
    must_be(atom, Campo),
    retractall(resposta(Campo, _)),
    assertz(resposta(Campo, Valor)).

%% definir_perfil(+ListaDePares) — carrega um perfil inteiro de uma vez.
%% Aceita pares Campo-Valor. Usado por demo/1 e pelos testes.
definir_perfil(Pares) :-
    limpar_perfil(),
    forall(member(Campo-Valor, Pares), definir_resposta(Campo, Valor)).

limpar_perfil :-
    retractall(resposta(_, _)).

%% perfil_atual(-Pares) — devolve o perfil na ordem canônica dos campos.
perfil_atual(Pares) :-
    findall(Campo-Valor,
            ( campo(Campo, _, _), resposta(Campo, Valor) ),
            Pares).

campos_faltantes(Faltantes) :-
    findall(Campo,
            ( campo(Campo, _, _), \+ resposta(Campo, _) ),
            Faltantes).

perfil_completo :-
    campos_faltantes([]).

%% -------------------------------------------------------------------------
%% Acessores derivados — normalizam campos de múltipla escolha
%% -------------------------------------------------------------------------

%% lesoes(-Lista) — lista de lesões efetivas ([] quando 'nenhuma').
lesoes(Lista) :-
    (   resposta(lesao, L0)
    ->  normalizar_multi(L0, nenhuma, Lista)
    ;   Lista = []
    ).

%% condicoes(-Lista) — idem para condições médicas.
condicoes(Lista) :-
    (   resposta(condicao, C0)
    ->  normalizar_multi(C0, nenhuma, Lista)
    ;   Lista = []
    ).

normalizar_multi(Valor, Vazio, Lista) :-
    (   is_list(Valor) -> Bruta = Valor ; Bruta = [Valor] ),
    exclude(==(Vazio), Bruta, Lista).
