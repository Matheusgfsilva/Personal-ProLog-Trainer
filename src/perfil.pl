%% -*- mode: prolog; coding: utf-8 -*-
%% =========================================================================
%% MÓDULO: perfil
%% Camada de derivação: combina as respostas cruas (usuario) com as regras
%% de classificação (classificacao/regras) e expõe uma visão já interpretada
%% do usuário. É o único ponto onde "dado bruto" vira "conhecimento".
%% =========================================================================

:- module(perfil, [
       perfil_nivel/1,
       perfil_objetivo/1,
       perfil_split/1,
       perfil_max_exercicios/1,
       perfil_imc/1,
       perfil_composicao/1,
       perfil_recuperacao/2,
       perfil_risco_articular/1,
       perfil_grupos_foco/1,
       perfil_eh_foco/1,
       perfil_volume_semanal/2,
       perfil_dificuldades/1,
       perfil_equipamentos/1,
       perfil_ajuste_volume/1,
       perfil_resumo/1
   ]).

:- use_module(usuario).
:- use_module(classificacao).
:- use_module(regras).
:- use_module(exercicios).
:- use_module(seguranca, [ajuste_aquecimento_condicao/2]).

%% -------------------------------------------------------------------------
%% Classificações diretas
%% -------------------------------------------------------------------------

perfil_nivel(Nivel) :-
    resposta(tempo_treino, Tempo),
    classificar_nivel(Tempo, Nivel).

perfil_objetivo(Objetivo) :-
    resposta(objetivo, Objetivo).

perfil_split(Split) :-
    resposta(dias, Dias),
    perfil_nivel(Nivel),
    split(Dias, Nivel, Split).

%% perfil_max_exercicios(-Max)
%% Duas restrições independentes, e vence a mais apertada:
%%   (a) tabela tempo -> exercícios da P9;
%%   (b) orçamento real de tempo, que depende do descanso do objetivo.
perfil_max_exercicios(Max) :-
    resposta(tempo_sessao, Minutos),
    max_exercicios(Minutos, PorTabela),
    perfil_objetivo(Objetivo),
    custo_exercicio(Objetivo, Custo),
    tempo_util(Minutos, Util),
    PorTempo is max(3, Util // Custo),
    Max is min(PorTabela, PorTempo).

%% Tempo líquido de treino = sessão - aquecimento previsto.
tempo_util(Minutos, Util) :-
    aquecimento_previsto(Minutos, Aquecimento),
    Util is max(15, Minutos - Aquecimento).

%% aquecimento_previsto(+TempoDeSessao, -Minutos)
%% Base da coluna "Aquecimento" da P9, acrescida dos ajustes por horário
%% (manhã) e por condição médica (asma, artrite).
aquecimento_previsto(Sessao, Total) :-
    aquecimento_base(Sessao, Base),
    ( resposta(horario, manha) -> Horario = 5 ; Horario = 0 ),
    condicoes(Condicoes),
    findall(M, ( member(C, Condicoes), ajuste_aquecimento_condicao(C, M) ), Ms),
    sum_list(Ms, PorCondicao),
    Total is Base + Horario + PorCondicao.

aquecimento_base(30,   5).
aquecimento_base(45,   8).
aquecimento_base(60,  10).
aquecimento_base(75,  10).
aquecimento_base(90,  12).
aquecimento_base(120, 15).

perfil_imc(IMC) :-
    resposta(peso, Peso),
    resposta(altura, Altura),
    calcular_imc(Peso, Altura, IMC).

%% perfil_composicao(-Descricao)
%% Descricao = bf(Classe, Valor) | imc(Classe, Valor)
perfil_composicao(Descricao) :-
    resposta(sexo, Sexo),
    resposta(bf, BF),
    perfil_imc(IMC),
    composicao(Sexo, BF, IMC, Descricao).

perfil_recuperacao(Fator, Intervalo) :-
    resposta(idade, Idade),
    fator_recuperacao(Idade, Fator),
    intervalo_recuperacao(Fator, Intervalo).

perfil_risco_articular(Risco) :-
    resposta(peso, Peso),
    risco_articular(Peso, Risco).

perfil_dificuldades(Dificuldades) :-
    perfil_nivel(Nivel),
    dificuldades_permitidas(Nivel, Dificuldades).

%% perfil_equipamentos(-Lista) — equipamentos liberados pelo perfil de acesso.
perfil_equipamentos(Equipamentos) :-
    resposta(equipamento, Perfil),
    nivel_equipamento(Perfil, Equipamentos).

%% -------------------------------------------------------------------------
%% Foco muscular
%% -------------------------------------------------------------------------

perfil_grupos_foco(Grupos) :-
    resposta(foco, Foco),
    grupos_do_foco(Foco, Grupos).

perfil_eh_foco(Grupo) :-
    perfil_grupos_foco(Grupos),
    memberchk(Grupo, Grupos).

%% -------------------------------------------------------------------------
%% Volume semanal por grupo muscular
%%
%%   Volume = round(Base x FatorIdade x FatorComposicao)
%%            + extra do foco  - compensação nos acessórios
%%
%% Limitado à janela produtiva de 6 a 20 séries/semana (MEV..MRV).
%% -------------------------------------------------------------------------

perfil_ajuste_volume(Fator) :-
    resposta(idade, Idade),
    ajuste_volume_idade(Idade, FatorIdade),
    fator_composicao(FatorComposicao),
    Fator is FatorIdade * FatorComposicao.

%% BF% muito baixo compromete a recuperação — reduzir 10% do volume (P6).
fator_composicao(0.9) :-
    perfil_composicao(bf(muito_baixo, _)),
    !.
fator_composicao(1.0).

perfil_volume_semanal(Grupo, Series) :-
    grupo_muscular(Grupo),
    perfil_nivel(Nivel),
    volume_base(Nivel, Base),
    perfil_ajuste_volume(Fator),
    Ajustado is Base * Fator,
    extra_do_grupo(Grupo, Extra),
    compensacao_do_grupo(Grupo, Compensacao),
    Bruto is round(Ajustado) + Extra - Compensacao,
    limitar(Bruto, 6, 20, Series).

%% Volume adicional quando o grupo está em foco (P13).
extra_do_grupo(Grupo, Extra) :-
    (   perfil_eh_foco(Grupo)
    ->  resposta(foco, Foco),
        volume_extra(Foco, Total),
        perfil_grupos_foco(Grupos),
        length(Grupos, N),
        Extra is round(Total / N)
    ;   Extra = 0
    ).

%% Para manter o volume total gerenciável, acessórios cedem 1 série quando
%% existe um grupo em especialização.
compensacao_do_grupo(Grupo, 1) :-
    \+ perfil_grupos_foco([]),
    \+ perfil_eh_foco(Grupo),
    memberchk(Grupo, [panturrilha, antebraco, abdomen]),
    !.
compensacao_do_grupo(_, 0).

limitar(Valor, Min, _, Min)   :- Valor < Min, !.
limitar(Valor, _, Max, Max)   :- Valor > Max, !.
limitar(Valor, _, _, Valor).

%% -------------------------------------------------------------------------
%% perfil_resumo(-ListaDeChave-Valor)
%% Visão consolidada usada pelo relatório.
%% -------------------------------------------------------------------------

perfil_resumo([
        nivel-Nivel,
        split-SplitNome,
        imc-IMCArred,
        classe_imc-ClasseIMC,
        composicao-Composicao,
        recuperacao-Fator,
        intervalo-Intervalo,
        risco_articular-Risco,
        max_exercicios-Max
    ]) :-
    perfil_nivel(Nivel),
    perfil_split(Split),
    nome_split(Split, SplitNome),
    perfil_imc(IMC),
    IMCArred is round(IMC * 10) / 10,
    classificar_imc(IMC, ClasseIMC),
    perfil_composicao(Composicao),
    perfil_recuperacao(Fator, Intervalo),
    perfil_risco_articular(Risco),
    perfil_max_exercicios(Max).
