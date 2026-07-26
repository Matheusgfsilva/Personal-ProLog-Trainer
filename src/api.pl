%% -*- mode: prolog; coding: utf-8 -*-
%% =========================================================================
%% MÓDULO: api
%% Ponte entre o motor de inferência e o mundo JSON.
%%
%% Duas responsabilidades:
%%   1. validar e normalizar as respostas que chegam do navegador,
%%      reaproveitando os tipos declarados em campo/3;
%%   2. serializar o programa deduzido em um dicionário JSON.
%%
%% Nenhuma regra de treino vive aqui — este módulo só traduz.
%% =========================================================================

:- module(api, [
       metadados_json/1,
       exemplo_json/2,
       respostas_validas/3,
       programa_json/1
   ]).

:- use_module(usuario).
:- use_module(perguntas, [explicacao/2]).
:- use_module(perfil).
:- use_module(regras).
:- use_module(filtros).
:- use_module(montagem).
:- use_module(seguranca).
:- use_module(nutricao).
:- use_module(aquecimento).
:- use_module(exercicios).
:- use_module(classificacao).
:- use_module(perfis, [perfil_exemplo/2]).

%% =========================================================================
%% 1. METADADOS — o formulário do navegador é construído a partir daqui,
%%    então acrescentar um campo/3 faz surgir um campo novo na interface.
%% =========================================================================

metadados_json(_{campos: Campos, perfis: Perfis}) :-
    findall(C, campo_json(C), Campos),
    findall(P, perfil_exemplo(P, _), Perfis).

campo_json(Json) :-
    campo(Nome, Rotulo, Tipo),
    tipo_json(Tipo, TipoNome, Extras),
    ( explicacao(Nome, Texto) -> Explicacao = Texto ; Explicacao = '' ),
    Base = _{nome: Nome, rotulo: Rotulo, tipo: TipoNome, explicacao: Explicacao},
    foldl(adicionar_chave, Extras, Base, Json).

adicionar_chave(Chave-Valor, Dict0, Dict) :-
    put_dict(Chave, Dict0, Valor, Dict).

tipo_json(texto,                  texto,   []).
tipo_json(inteiro(Min, Max),      inteiro, [min-Min, max-Max]).
tipo_json(numero(Min, Max),       numero,  [min-Min, max-Max]).
tipo_json(numero_ou(Min, Max, A), numero_ou, [min-Min, max-Max, alternativa-A]).
tipo_json(opcao(Opcoes),          opcao,   [opcoes-Opcoes]).
tipo_json(multi(Opcoes),          multi,   [opcoes-Opcoes]).

%% exemplo_json(+Nome, -Respostas) — perfil pronto para preencher o formulário.
exemplo_json(Nome, Respostas) :-
    perfil_exemplo(Nome, Pares),
    findall(Campo-Valor, member(Campo-Valor, Pares), Lista),
    dict_pairs(Respostas, _, Lista).

%% =========================================================================
%% 2. VALIDAÇÃO
%%
%% respostas_validas(+Dict, -Pares, -Erros)
%% Devolve os pares Campo-Valor já normalizados e a lista de erros. Um campo
%% ausente ou inválido vira um erro descritivo — nunca um valor "chutado".
%% =========================================================================

respostas_validas(Dict, Pares, Erros) :-
    findall(Resultado, validar_campo(Dict, Resultado), Resultados),
    partition([ok(_, _)]>>true, Resultados, Oks, Falhas),
    findall(C-V, member(ok(C, V), Oks), Pares),
    findall(E, member(erro(E), Falhas), Erros).

validar_campo(Dict, Resultado) :-
    campo(Campo, Rotulo, Tipo),
    (   get_dict(Campo, Dict, Bruto)
    ->  (   normalizar(Tipo, Bruto, Valor)
        ->  Resultado = ok(Campo, Valor)
        ;   format(atom(Msg), 'Valor inválido para "~w": ~w', [Rotulo, Bruto]),
            Resultado = erro(Msg)
        )
    ;   format(atom(Msg), 'Campo obrigatório não informado: "~w"', [Rotulo]),
        Resultado = erro(Msg)
    ).

%% normalizar(+Tipo, +ValorRecebido, -ValorInterno)

normalizar(texto, Bruto, Valor) :-
    texto_nao_vazio(Bruto, Valor).

normalizar(inteiro(Min, Max), Bruto, Valor) :-
    para_numero(Bruto, Valor),
    integer(Valor),
    Valor >= Min, Valor =< Max.

normalizar(numero(Min, Max), Bruto, Valor) :-
    para_numero(Bruto, Valor),
    Valor >= Min, Valor =< Max.

normalizar(numero_ou(Min, Max, Alt), Bruto, Valor) :-
    (   para_atomo(Bruto, Alt)
    ->  Valor = Alt
    ;   para_numero(Bruto, Valor),
        Valor >= Min, Valor =< Max
    ).

normalizar(opcao(Opcoes), Bruto, Valor) :-
    (   para_numero(Bruto, N), memberchk(N, Opcoes)
    ->  Valor = N
    ;   para_atomo(Bruto, A), memberchk(A, Opcoes),
        Valor = A
    ).

normalizar(multi(Opcoes), Bruto, Valor) :-
    (   is_list(Bruto) -> Lista = Bruto ; Lista = [Bruto] ),
    Lista \== [],
    maplist([B, A]>>( para_atomo(B, A), memberchk(A, Opcoes) ), Lista, Atomos),
    sort(Atomos, Valor).

texto_nao_vazio(Bruto, Valor) :-
    ( atom(Bruto) -> Texto = Bruto ; atom_string(Texto, Bruto) ),
    normalize_space(atom(Valor), Texto),
    Valor \== ''.

para_numero(N, N) :- number(N), !.
para_numero(B, N) :-
    atom_string(A, B),
    atom_number(A, N).

para_atomo(A, A) :- atom(A), !.
para_atomo(B, A) :- atom_string(A, B).

%% =========================================================================
%% 3. SERIALIZAÇÃO DO PROGRAMA
%%    Pressupõe que o perfil já está carregado na thread corrente.
%% =========================================================================

programa_json(Json) :-
    montar_programa(Programa),
    Programa = programa(_, NomeSplit, Sessoes),
    resposta(nome, Nome),
    json_perfil(Perfil),
    json_restricoes(Restricoes),
    json_estrategia(NomeSplit, Estrategia),
    json_substituicoes(Substituicoes),
    json_volume_alvo(VolumeAlvo),
    maplist(json_sessao, Sessoes, SessoesJson),
    json_verificacao(Programa, Verificacao),
    json_periodizacao(Periodizacao),
    json_cardio(Cardio),
    json_tecnicas(Tecnicas),
    json_nutricao(Nutricao),
    json_cooldown(Cooldown),
    findall(_{sinal: S, acao: A}, red_flag(S, A), RedFlags),
    disclaimer(Disclaimer),
    Json = _{
        nome: Nome,
        perfil: Perfil,
        restricoes: Restricoes,
        estrategia: Estrategia,
        substituicoes: Substituicoes,
        volumeAlvo: VolumeAlvo,
        sessoes: SessoesJson,
        verificacao: Verificacao,
        periodizacao: Periodizacao,
        cardio: Cardio,
        tecnicas: Tecnicas,
        nutricao: Nutricao,
        cooldown: Cooldown,
        redFlags: RedFlags,
        disclaimer: Disclaimer
    }.

%% --- Perfil e classificações ---------------------------------------------

json_perfil(_{
        sexo: Sexo, idade: Idade, peso: Peso, altura: Altura,
        nivel: Nivel, imc: IMCArred, classeImc: ClasseIMC,
        composicao: Composicao,
        recuperacao: Recuperacao, intervalo: Intervalo,
        riscoArticular: Risco, maxExercicios: Max,
        equipamentos: Equipamentos,
        baseDisponivel: Disponiveis, baseTotal: Total
    }) :-
    resposta(sexo, Sexo), resposta(idade, Idade),
    resposta(peso, Peso), resposta(altura, Altura),
    perfil_nivel(Nivel),
    perfil_imc(IMC),
    IMCArred is round(IMC * 10) / 10,
    classificar_imc(IMC, ClasseIMC),
    perfil_composicao(Comp),
    descrever_composicao(Comp, Composicao),
    perfil_recuperacao(Recuperacao, Intervalo),
    perfil_risco_articular(Risco),
    perfil_max_exercicios(Max),
    perfil_equipamentos(Equipamentos),
    cobertura_da_base(Disponiveis, Total).

descrever_composicao(bf(Classe, Valor), Desc) :-
    format(atom(Desc), '~w% de gordura — ~w', [Valor, Classe]).
descrever_composicao(imc(Classe, _), Desc) :-
    format(atom(Desc), 'estimada pelo IMC — ~w', [Classe]).

%% --- Restrições clínicas -------------------------------------------------

json_restricoes(_{lesoes: Lesoes, condicoes: Condicoes, protocolos: Protocolos}) :-
    lesoes(Lesoes),
    condicoes(Condicoes),
    findall(_{condicao: C, alertas: Alertas, recomendacoes: Recs},
            ( member(C, Condicoes),
              findall(T, protocolo(C, alerta, T), Alertas),
              findall(T, protocolo(C, recomendacao, T), Recs)
            ),
            Protocolos).

%% --- Estratégia ----------------------------------------------------------

json_estrategia(NomeSplit, _{
        split: NomeSplit, dias: Dias, tempoSessao: Minutos,
        objetivo: Objetivo, foco: Foco,
        reps: Reps, seriesMin: SMin, seriesMax: SMax,
        rpe: RPE, rir: RIR, percentual1rm: Percent, tempoExecucao: Tempo,
        proporcaoComposto: Prop
    }) :-
    resposta(dias, Dias),
    resposta(tempo_sessao, Minutos),
    resposta(objetivo, Objetivo),
    resposta(foco, Foco),
    parametros(Objetivo, params(Reps, SMin, SMax, RPE, RIR, Percent, Tempo)),
    proporcao_composto(Objetivo, Prop).

%% --- Substituições -------------------------------------------------------

json_substituicoes(Json) :-
    substituicoes_sugeridas(Trocas),
    findall(_{lesao: L, proibido: P, substituto: S, motivo: M},
            member(troca(L, P, S, M), Trocas),
            Json).

%% --- Volume ---------------------------------------------------------------

json_volume_alvo(Json) :-
    findall(_{grupo: G, series: V},
            ( grupo_muscular(G), perfil_volume_semanal(G, V) ),
            Json).

json_verificacao(Programa, Json) :-
    volume_realizado(Programa, Volumes),
    findall(_{grupo: G, alvo: Alvo, prescrito: S, situacao: Situacao},
            ( member(G-S, Volumes),
              perfil_volume_semanal(G, Alvo),
              situacao_volume(S, Alvo, Situacao)
            ),
            Json).

situacao_volume(S, Alvo, abaixo) :- S < Alvo - 2, !.
situacao_volume(S, Alvo, acima)  :- S > Alvo + 2, !.
situacao_volume(_, _,    dentro).

%% --- Sessões --------------------------------------------------------------

json_sessao(sessao_montada(Ordem, Nome, cardio, Recomendacao, _),
            _{ordem: Ordem, nome: Nome, tipo: cardio,
              recomendacao: Recomendacao, aquecimento: null, exercicios: []}) :- !.

json_sessao(sessao_montada(Ordem, Nome, musculacao, Aquecimento, Prescricoes),
            _{ordem: Ordem, nome: Nome, tipo: musculacao,
              recomendacao: null, aquecimento: AqJson, exercicios: Exercicios}) :-
    json_aquecimento(Aquecimento, AqJson),
    maplist(json_prescricao, Prescricoes, Exercicios).

json_aquecimento(aquecimento(Segmento, Fases, Total),
                 _{segmento: Segmento, total: Total, fases: FasesJson}) :-
    findall(_{fase: F, descricao: D, minutos: M},
            member(fase(F, D, M), Fases),
            FasesJson).

json_prescricao(prescricao(Nome, Grupo, Tipo, Series, Reps, RPE, Descanso, Tempo, Dica),
                _{nome: Nome, grupo: Grupo, tipo: Tipo, series: Series,
                  reps: Reps, rpe: RPE, descanso: Descanso, tempo: Tempo,
                  dica: Dica, equipamento: Equipamento, dificuldade: Dificuldade}) :-
    (   exercicio(_, Nome, _, _, _, Dificuldade, Equipamento, _, _)
    ->  true
    ;   Dificuldade = desconhecida, Equipamento = desconhecido
    ).

%% --- Periodização, cardio, técnicas ---------------------------------------

json_periodizacao(_{deload: Frequencia, estrategia: Estrategia,
                    mesociclo: Mesociclo,
                    regraProgressao: RP, regraEstagnacao: RE}) :-
    perfil_nivel(Nivel),
    periodizacao(Nivel, Frequencia, Estrategia),
    findall(_{semana: S, rpe: R, volume: V, descricao: D},
            progressao_mesociclo(S, R, V, D),
            Mesociclo),
    regra_progressao(RP),
    regra_estagnacao(RE).

json_cardio(_{tipo: Tipo, frequencia: Freq, duracao: Duracao, quando: Quando}) :-
    resposta(objetivo, Objetivo),
    cardio(Objetivo, Tipo, Freq, Duracao, Quando).

%% Técnicas avançadas só fazem sentido a partir do nível intermediário.
json_tecnicas(Json) :-
    perfil_nivel(Nivel),
    (   memberchk(Nivel, [intermediario, avancado, elite])
    ->  findall(_{nome: N, como: C, quando: Q, exemplo: E},
                tecnica_intensidade(N, C, Q, E),
                Json)
    ;   Json = []
    ).

%% --- Nutrição -------------------------------------------------------------

json_nutricao(_{calorias: Ajuste, macros: Macros, timing: Timing,
                sono: Sono, hidratacaoDiaria: _{min: HMin, max: HMax},
                hidratacao: Hidratacao}) :-
    resposta(peso, Peso),
    plano_nutricional(Peso, plano(_, Ajuste, Alvos)),
    findall(_{macro: M, min: Min, max: Max, observacao: Obs},
            member(alvo(M, Min, Max, Obs), Alvos),
            Macros),
    findall(_{momento: Mo, recomendacao: R}, timing(Mo, R), Timing),
    findall(_{aspecto: A, recomendacao: R}, sono(A, R), Sono),
    hidratacao_diaria(Peso, faixa(HMin, HMax)),
    findall(_{momento: Mo, recomendacao: R}, hidratacao(Mo, R), Hidratacao).

%% --- Volta à calma --------------------------------------------------------

json_cooldown(_{etapas: Etapas, alongamentos: Alongamentos}) :-
    cooldown(Lista),
    findall(_{nome: N, descricao: D, duracao: Du},
            member(etapa(N, D, Du), Lista),
            Etapas),
    findall(_{grupo: G, descricao: D},
            alongamento(G, D),
            Alongamentos).
