%% -*- mode: prolog; coding: utf-8 -*-
%% =========================================================================
%% Suíte de testes (plunit)
%%
%%     $ swipl -g "run_tests, halt" -g "halt(1)" tests/test_sistema.pl
%%     ou simplesmente: ./run.sh test
%% =========================================================================

:- set_prolog_flag(encoding, utf8).

:- use_module('../src/exercicios').
:- use_module('../src/usuario').
:- use_module('../src/classificacao').
:- use_module('../src/regras').
:- use_module('../src/seguranca').
:- use_module('../src/perfil').
:- use_module('../src/filtros').
:- use_module('../src/aquecimento').
:- use_module('../src/nutricao').
:- use_module('../src/montagem').
:- use_module('../src/perfis').
:- use_module('../src/api').
:- use_module('../src/main').

%% -------------------------------------------------------------------------
%% Integridade da base de conhecimento
%% -------------------------------------------------------------------------

:- begin_tests(base_exercicios).

test('a base tem 92 exercícios') :-
    total_exercicios(92).

test('todo exercício tem grupo muscular declarado', [forall(
        exercicio(_, Nome, Grupo, _, _, _, _, _, _))]) :-
    ( grupo_muscular(Grupo) -> true
    ; throw(grupo_invalido(Nome, Grupo)) ).

test('todo exercício tem tipo válido', [forall(
        exercicio(_, Nome, _, _, Tipo, _, _, _, _))]) :-
    ( tipo_exercicio(Tipo) -> true
    ; throw(tipo_invalido(Nome, Tipo)) ).

test('todo exercício tem dificuldade válida', [forall(
        exercicio(_, Nome, _, _, _, Dif, _, _, _))]) :-
    ( memberchk(Dif, [iniciante, intermediario, avancado]) -> true
    ; throw(dificuldade_invalida(Nome, Dif)) ).

test('todo exercício usa um equipamento conhecido', [forall(
        exercicio(_, Nome, _, _, _, _, Equip, _, _))]) :-
    ( memberchk(Equip, [barra, halteres, maquina, cabo, corpo]) -> true
    ; throw(equipamento_invalido(Nome, Equip)) ).

test('contraindicações só citam lesões do domínio', [forall(
        exercicio(_, Nome, _, _, _, _, _, CI, _))]) :-
    Lesoes = [ombro, joelho, lombar, quadril, cotovelo, punho],
    ( subtract(CI, Lesoes, []) -> true
    ; throw(contraindicacao_invalida(Nome, CI)) ).

test('identificadores são únicos') :-
    findall(Id, exercicio(Id, _, _, _, _, _, _, _, _), Ids),
    sort(Ids, Unicos),
    length(Ids, N), length(Unicos, N).

test('nomes são únicos') :-
    findall(Nome, exercicio(_, Nome, _, _, _, _, _, _, _), Nomes),
    sort(Nomes, Unicos),
    length(Nomes, N), length(Unicos, N).

test('todo grupo muscular tem ao menos 2 exercícios', [forall(
        grupo_muscular(Grupo))]) :-
    aggregate_all(count, exercicio(_, _, Grupo, _, _, _, _, _, _), N),
    N >= 2.

test('toda substituição referencia exercícios existentes', [forall(
        substituicao(_, Proibido, Substituto, _))]) :-
    once(exercicio(_, Proibido, _, _, _, _, _, _, _)),
    once(exercicio(_, Substituto, _, _, _, _, _, _, _)).

test('o substituto nunca compartilha a contraindicação da lesão', [forall(
        substituicao(Lesao, _, Substituto, _))]) :-
    exercicio(_, Substituto, _, _, _, _, _, CI, _),
    \+ memberchk(Lesao, CI).

:- end_tests(base_exercicios).

%% -------------------------------------------------------------------------
%% Regras de classificação
%% -------------------------------------------------------------------------

:- begin_tests(classificacao).

test('tempo de treino mapeia para nível', [forall(
        member(T-N, [nunca-iniciante, ate_6_meses-iniciante,
                     de_6m_a_2a-intermediario, de_2a_a_5a-avancado,
                     mais_de_5_anos-elite]))]) :-
    classificar_nivel(T, N).

test('IMC de 70kg e 175cm fica em torno de 22.9') :-
    calcular_imc(70, 175, IMC),
    IMC > 22.8, IMC < 23.0.

test('classificação de IMC nas fronteiras') :-
    classificar_imc(18.4, abaixo_peso),
    classificar_imc(18.5, normal),
    classificar_imc(24.9, normal),
    classificar_imc(25.0, sobrepeso),
    classificar_imc(29.9, sobrepeso),
    classificar_imc(30.0, obesidade).

test('limiares de gordura diferem por sexo') :-
    classificar_bf(masculino, 26, alto),
    classificar_bf(feminino,  26, normal),
    classificar_bf(masculino,  9, muito_baixo),
    classificar_bf(feminino,  15, muito_baixo).

test('volume cai com a idade') :-
    ajuste_volume_idade(40, 1.0),
    ajuste_volume_idade(60, 0.8),
    ajuste_volume_idade(70, 0.6).

test('recuperação desacelera com a idade') :-
    fator_recuperacao(25, rapida),
    fator_recuperacao(45, moderada),
    fator_recuperacao(60, lenta).

test('BF informado tem precedência sobre o IMC') :-
    composicao(masculino, 12, 31.0, bf(otimo, 12)).

test('sem BF o sistema recai no IMC') :-
    composicao(masculino, nao_sei, 31.0, imc(obesidade, 31.0)).

:- end_tests(classificacao).

%% -------------------------------------------------------------------------
%% Motor de regras
%% -------------------------------------------------------------------------

:- begin_tests(motor_de_regras).

test('a dedução do split é determinística e total', [forall(
        ( member(D, [2,3,4,5,6]),
          member(N, [iniciante, intermediario, avancado, elite]) ))]) :-
    findall(S, split(D, N, S), Splits),
    Splits = [Unico],
    nome_split(Unico, _).

test('iniciante nunca sai do Full Body', [forall(
        member(D, [2,3,4,5,6]))]) :-
    split(D, iniciante, Split),
    atom_concat(full_body, _, Split).

test('todo split declarado tem sessões') :-
    forall(nome_split(Split, _),
           ( sessoes_do_split(Split, Sessoes), Sessoes \== [] )).

test('o número de sessões bate com os dias disponíveis', [forall(
        ( member(D, [2,3,4,5,6]),
          member(N, [iniciante, intermediario, avancado, elite]) ))]) :-
    split(D, N, Split),
    sessoes_do_split(Split, Sessoes),
    length(Sessoes, D).

test('sessões só citam grupos musculares válidos') :-
    forall(( sessao(_, _, _, musculacao, Grupos), member(G, Grupos) ),
           grupo_muscular(G)).

test('todo objetivo define parâmetros e descansos', [forall(
        member(O, [hipertrofia, forca, emagrecimento, resistencia, saude_geral]))]) :-
    parametros(O, params(_, Min, Max, _, _, _, _)),
    Min =< Max,
    descanso(O, composto, _),
    descanso(O, isolador, _),
    cardio(O, _, _, _, _),
    custo_exercicio(O, _).

test('volume base cresce com o nível') :-
    volume_base(iniciante, A), volume_base(intermediario, B),
    volume_base(avancado, C), volume_base(elite, D),
    A < B, B < C, C < D.

test('séries por exercício respeitam o teto') :-
    teto_series_exercicio(Teto),
    forall(( member(O, [hipertrofia, forca, emagrecimento, resistencia, saude_geral]),
             member(T, [composto, isolador]),
             member(F, [true, false]) ),
           ( series_exercicio(O, T, F, S), S =< Teto, S >= 2 )).

:- end_tests(motor_de_regras).

%% -------------------------------------------------------------------------
%% Filtros — a parte crítica para a segurança do usuário
%% -------------------------------------------------------------------------

:- begin_tests(filtros, [setup(definir_perfil_base), cleanup(limpar_perfil)]).

definir_perfil_base :-
    perfil_exemplo(intermediario, Pares),
    definir_perfil(Pares).

test('sem restrições, quase toda a base fica disponível') :-
    cobertura_da_base(D, T),
    D > 0.8 * T.

test('lesão de ombro remove o desenvolvimento militar') :-
    perfil_exemplo(intermediario, Base),
    selectchk(lesao-_, Base, lesao-[ombro], ComLesao),
    definir_perfil(ComLesao),
    \+ exercicio_permitido('Desenvolvimento militar'),
    exercicio_permitido('Landmine press').

test('lesão lombar remove o sumo deadlift e mantém o hip thrust') :-
    perfil_exemplo(intermediario, Base),
    selectchk(lesao-_, Base, lesao-[lombar], ComLesao),
    definir_perfil(ComLesao),
    \+ exercicio_permitido('Sumo deadlift'),
    exercicio_permitido('Hip thrust').

test('nenhum exercício disponível contraria uma lesão declarada') :-
    perfil_exemplo(lesionado, Pares),
    definir_perfil(Pares),
    lesoes(Lesoes),
    forall(( grupo_muscular(G),
             exercicios_disponiveis(G, Lista),
             member(ex(_, Nome, _, _, _, _, _), Lista) ),
           ( exercicio(_, Nome, _, _, _, _, _, CI, _),
             intersection(CI, Lesoes, []) )).

test('peso corporal só libera exercícios com o próprio corpo') :-
    perfil_exemplo(casa, Pares),
    definir_perfil(Pares),
    forall(( grupo_muscular(G),
             exercicios_disponiveis(G, Lista),
             member(ex(_, _, _, _, _, Equip, _), Lista) ),
           Equip == corpo).

test('iniciante não recebe exercício avançado') :-
    perfil_exemplo(iniciante, Pares),
    definir_perfil(Pares),
    forall(( grupo_muscular(G),
             exercicios_disponiveis(G, Lista),
             member(ex(_, _, _, _, Dif, _, _), Lista) ),
           Dif == iniciante).

test('cardiopatia elimina exercícios acima da cabeça') :-
    perfil_exemplo(clinico, Pares),
    definir_perfil(Pares),
    \+ exercicio_permitido('Desenvolvimento militar'),
    \+ exercicio_permitido('Arnold press').

test('hipertensão elimina isometrias sustentadas') :-
    perfil_exemplo(clinico, Pares),
    definir_perfil(Pares),
    \+ exercicio_permitido('Prancha frontal'),
    \+ exercicio_permitido('Wall sit').

test('substituições sugeridas apontam para exercícios liberados') :-
    perfil_exemplo(lesionado, Pares),
    definir_perfil(Pares),
    substituicoes_sugeridas(Trocas),
    Trocas \== [],
    forall(member(troca(_, _, Substituto, _), Trocas),
           exercicio_permitido(Substituto)).

:- end_tests(filtros).

%% -------------------------------------------------------------------------
%% Montagem do programa — propriedades que valem para TODOS os perfis
%% -------------------------------------------------------------------------

:- begin_tests(montagem, [cleanup(limpar_perfil)]).

test('todo perfil de exemplo gera um programa', [forall(
        perfil_exemplo(Nome, _))]) :-
    perfil_exemplo(Nome, Pares),
    definir_perfil(Pares),
    montar_programa(programa(_, _, Sessoes)),
    Sessoes \== [].

test('o programa tem uma sessão por dia disponível', [forall(
        perfil_exemplo(Nome, _))]) :-
    perfil_exemplo(Nome, Pares),
    definir_perfil(Pares),
    resposta(dias, Dias),
    montar_programa(programa(_, _, Sessoes)),
    length(Sessoes, Dias).

test('nenhuma sessão estoura o teto de exercícios', [forall(
        perfil_exemplo(Nome, _))]) :-
    perfil_exemplo(Nome, Pares),
    definir_perfil(Pares),
    perfil_max_exercicios(Max),
    montar_programa(programa(_, _, Sessoes)),
    forall(member(sessao_montada(_, _, musculacao, _, P), Sessoes),
           ( length(P, N), N =< Max )).

test('nenhuma sessão fica vazia', [forall(
        perfil_exemplo(Nome, _))]) :-
    perfil_exemplo(Nome, Pares),
    definir_perfil(Pares),
    montar_programa(programa(_, _, Sessoes)),
    forall(member(sessao_montada(_, _, musculacao, _, P), Sessoes),
           P \== []).

test('a regra dos 10 sets é respeitada em toda sessão', [forall(
        perfil_exemplo(Nome, _))]) :-
    perfil_exemplo(Nome, Pares),
    definir_perfil(Pares),
    teto_series_sessao(Teto),
    montar_programa(programa(_, _, Sessoes)),
    forall(( member(sessao_montada(_, _, musculacao, _, P), Sessoes),
             member(prescricao(_, Grupo, _, _, _, _, _, _, _), P) ),
           ( findall(S, member(prescricao(_, Grupo, _, S, _, _, _, _, _), P), L),
             sum_list(L, Total),
             Total =< Teto )).

test('compostos vêm antes de isoladores (core à parte)', [forall(
        perfil_exemplo(Nome, _))]) :-
    perfil_exemplo(Nome, Pares),
    definir_perfil(Pares),
    montar_programa(programa(_, _, Sessoes)),
    forall(member(sessao_montada(_, _, musculacao, _, P), Sessoes),
           sem_composto_depois_de_isolador(P)).

sem_composto_depois_de_isolador(Prescricoes) :-
    exclude([prescricao(_, abdomen, _, _, _, _, _, _, _)]>>true,
            Prescricoes, SemCore),
    findall(T, member(prescricao(_, _, T, _, _, _, _, _, _), SemCore), Tipos),
    \+ ( append(_, [isolador|Resto], Tipos), memberchk(composto, Resto) ).

test('nenhum exercício se repete dentro da mesma sessão', [forall(
        perfil_exemplo(Nome, _))]) :-
    perfil_exemplo(Nome, Pares),
    definir_perfil(Pares),
    montar_programa(programa(_, _, Sessoes)),
    forall(member(sessao_montada(_, _, musculacao, _, P), Sessoes),
           ( findall(N, member(prescricao(N, _, _, _, _, _, _, _, _), P), Nomes),
             sort(Nomes, U),
             length(Nomes, Q), length(U, Q) )).

test('todo exercício prescrito é permitido pelos filtros', [forall(
        perfil_exemplo(Nome, _))]) :-
    perfil_exemplo(Nome, Pares),
    definir_perfil(Pares),
    montar_programa(programa(_, _, Sessoes)),
    forall(( member(sessao_montada(_, _, musculacao, _, P), Sessoes),
             member(prescricao(NomeEx, _, _, _, _, _, _, _, _), P) ),
           exercicio_permitido(NomeEx)).

test('o RPE é rebaixado quando há restrição clínica') :-
    perfil_exemplo(clinico, Pares),
    definir_perfil(Pares),
    montar_programa(programa(_, _, Sessoes)),
    forall(( member(sessao_montada(_, _, musculacao, _, P), Sessoes),
             member(prescricao(_, _, _, _, _, RPE, _, _, _), P) ),
           sub_atom(RPE, _, _, _, teto)).

test('o aquecimento matinal é mais longo') :-
    perfil_exemplo(intermediario, Base),
    selectchk(horario-_, Base, horario-tarde, DeTarde),
    definir_perfil(DeTarde),
    aquecimento_da_sessao([peito], aquecimento(_, _, Tarde)),
    selectchk(horario-_, Base, horario-manha, DeManha),
    definir_perfil(DeManha),
    aquecimento_da_sessao([peito], aquecimento(_, _, Manha)),
    Manha > Tarde.

test('treino de força cabe em menos exercícios que hipertrofia') :-
    perfil_exemplo(elite, Base),
    definir_perfil(Base),
    perfil_max_exercicios(ComForca),
    selectchk(objetivo-_, Base, objetivo-hipertrofia, ComHipertrofia),
    definir_perfil(ComHipertrofia),
    perfil_max_exercicios(MaxHipertrofia),
    ComForca < MaxHipertrofia.

:- end_tests(montagem).

%% -------------------------------------------------------------------------
%% Volume e nutrição
%% -------------------------------------------------------------------------

:- begin_tests(volume_e_nutricao, [cleanup(limpar_perfil)]).

test('o volume alvo fica na janela recuperável', [forall(
        perfil_exemplo(Nome, _))]) :-
    perfil_exemplo(Nome, Pares),
    definir_perfil(Pares),
    forall(( grupo_muscular(G), perfil_volume_semanal(G, V) ),
           ( V >= 6, V =< 20 )).

test('o foco muscular aumenta o volume do grupo escolhido') :-
    perfil_exemplo(intermediario, Base),
    selectchk(foco-_, Base, foco-nenhum, SemFoco),
    definir_perfil(SemFoco),
    perfil_volume_semanal(gluteos, VolSem),
    selectchk(foco-_, Base, foco-gluteos, ComFoco),
    definir_perfil(ComFoco),
    perfil_volume_semanal(gluteos, VolCom),
    VolCom > VolSem.

test('idade avançada reduz o volume alvo') :-
    perfil_exemplo(intermediario, Base),
    selectchk(idade-_, Base, idade-29, Jovem),
    definir_perfil(Jovem),
    perfil_volume_semanal(peito, VolJovem),
    selectchk(idade-_, Base, idade-70, Idoso),
    definir_perfil(Idoso),
    perfil_volume_semanal(peito, VolIdoso),
    VolIdoso < VolJovem.

test('os macros escalam com o peso corporal') :-
    perfil_exemplo(intermediario, Pares),
    definir_perfil(Pares),
    plano_nutricional(60, plano(_, _, A60)),
    plano_nutricional(90, plano(_, _, A90)),
    memberchk(alvo(proteina, Min60, _, _), A60),
    memberchk(alvo(proteina, Min90, _, _), A90),
    Min90 > Min60.

test('todo objetivo tem os três macronutrientes', [forall(
        member(O, [hipertrofia, forca, emagrecimento, resistencia, saude_geral]))]) :-
    macro(O, proteina, _, _, _),
    macro(O, carboidrato, _, _, _),
    macro(O, gordura, _, _, _),
    calorias(O, _).

:- end_tests(volume_e_nutricao).

%% -------------------------------------------------------------------------
%% Segurança e cobertura do domínio
%% -------------------------------------------------------------------------

:- begin_tests(seguranca).

test('toda condição médica tem protocolo com alerta e recomendação', [forall(
        member(C, [hipertensao, diabetes_tipo2, cardiopatia, asma, artrite]))]) :-
    once(protocolo(C, alerta, _)),
    once(protocolo(C, recomendacao, _)).

test('existem red flags cadastradas') :-
    aggregate_all(count, red_flag(_, _), N),
    N >= 5.

test('toda lesão do domínio tem ao menos uma substituição', [forall(
        member(L, [ombro, joelho, lombar, quadril, cotovelo, punho]))]) :-
    once(substituicao(L, _, _, _)).

test('toda lesão do domínio contraindica algum exercício', [forall(
        member(L, [ombro, joelho, lombar, quadril, cotovelo, punho]))]) :-
    once(( exercicio(_, _, _, _, _, _, _, CI, _), memberchk(L, CI) )).

test('todo campo do questionário tem rótulo e tipo', [forall(
        campo(C, _, _))]) :-
    campo(C, Rotulo, Tipo),
    atom(Rotulo),
    nonvar(Tipo).

test('o questionário tem exatamente 15 perguntas') :-
    aggregate_all(count, campo(_, _, _), 15).

test('todo grupo muscular tem alongamento cadastrado', [forall(
        grupo_muscular(G))]) :-
    once(alongamento(G, _)).

:- end_tests(seguranca).

%% -------------------------------------------------------------------------
%% Camada de API — validação da entrada vinda do navegador e serialização.
%% A validação é código de segurança: é ela que impede que um valor
%% arbitrário chegue ao motor de inferência.
%% -------------------------------------------------------------------------

:- begin_tests(api, [cleanup(limpar_perfil)]).

test('os metadados descrevem os 15 campos e os perfis de exemplo') :-
    metadados_json(Json),
    length(Json.campos, 15),
    Json.perfis \== [],
    forall(member(C, Json.campos),
           ( get_dict(nome, C, _), get_dict(rotulo, C, _), get_dict(tipo, C, _) )).

test('campos enumerados expõem suas opções', [forall(
        member(Campo, [sexo, objetivo, lesao, equipamento]))]) :-
    metadados_json(Json),
    member(C, Json.campos),
    get_dict(nome, C, Campo),
    !,
    get_dict(opcoes, C, Opcoes),
    Opcoes \== [].

test('todo perfil de exemplo passa pela validação', [forall(
        perfil_exemplo(Nome, _))]) :-
    exemplo_json(Nome, Respostas),
    respostas_validas(Respostas, Pares, []),
    length(Pares, 15).

test('respostas em texto são convertidas para os tipos internos') :-
    respostas_validas(_{ nome: "Matheus", sexo: "masculino", idade: "25",
                         peso: "78.5", altura: "180", bf: "nao_sei",
                         tempo_treino: "de_6m_a_2a", dias: "4",
                         tempo_sessao: "60", objetivo: "hipertrofia",
                         lesao: ["nenhuma"], condicao: ["nenhuma"],
                         foco: "costas", equipamento: "academia_completa",
                         horario: "noite" },
                      Pares, []),
    memberchk(idade-25, Pares),
    memberchk(peso-78.5, Pares),
    memberchk(bf-nao_sei, Pares),
    memberchk(dias-4, Pares),
    memberchk(sexo-masculino, Pares).

test('valor fora do domínio é rejeitado') :-
    exemplo_json(intermediario, Base),
    put_dict(sexo, Base, "indefinido", Ruim),
    respostas_validas(Ruim, _, Erros),
    Erros \== [].

test('número fora da faixa é rejeitado') :-
    exemplo_json(intermediario, Base),
    put_dict(idade, Base, 200, Ruim),
    respostas_validas(Ruim, _, Erros),
    Erros \== [].

test('campo ausente vira erro, nunca valor implícito') :-
    exemplo_json(intermediario, Base),
    del_dict(objetivo, Base, _, SemObjetivo),
    respostas_validas(SemObjetivo, Pares, Erros),
    Erros \== [],
    \+ memberchk(objetivo-_, Pares).

test('a serialização cobre todas as seções do relatório', [forall(
        perfil_exemplo(Nome, _))]) :-
    perfil_exemplo(Nome, Pares),
    definir_perfil(Pares),
    programa_json(Json),
    forall(member(Chave, [nome, perfil, restricoes, estrategia, substituicoes,
                          volumeAlvo, sessoes, verificacao, periodizacao,
                          cardio, tecnicas, nutricao, cooldown, redFlags,
                          disclaimer]),
           get_dict(Chave, Json, _)).

test('o JSON traz uma sessão por dia disponível', [forall(
        perfil_exemplo(Nome, _))]) :-
    perfil_exemplo(Nome, Pares),
    definir_perfil(Pares),
    resposta(dias, Dias),
    programa_json(Json),
    length(Json.sessoes, Dias).

test('toda sessão de musculação leva aquecimento e exercícios', [forall(
        perfil_exemplo(Nome, _))]) :-
    perfil_exemplo(Nome, Pares),
    definir_perfil(Pares),
    programa_json(Json),
    forall(( member(S, Json.sessoes), get_dict(tipo, S, musculacao) ),
           ( get_dict(aquecimento, S, Aq), Aq \== null,
             get_dict(exercicios, S, Ex), Ex \== [] )).

test('o JSON só descreve exercícios aprovados pelos filtros', [forall(
        perfil_exemplo(Nome, _))]) :-
    perfil_exemplo(Nome, Pares),
    definir_perfil(Pares),
    programa_json(Json),
    forall(( member(S, Json.sessoes), get_dict(exercicios, S, Lista),
             member(E, Lista), get_dict(nome, E, NomeEx) ),
           exercicio_permitido(NomeEx)).

test('técnicas avançadas não aparecem para iniciantes') :-
    perfil_exemplo(iniciante, Pares),
    definir_perfil(Pares),
    programa_json(Json),
    Json.tecnicas == [].

:- end_tests(api).
