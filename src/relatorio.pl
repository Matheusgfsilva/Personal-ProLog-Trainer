%% -*- mode: prolog; coding: utf-8 -*-
%% =========================================================================
%% MÓDULO: relatorio
%% Módulo 7 da arquitetura — exibição e exportação.
%% Toda a formatação vive aqui; nenhum outro módulo escreve na saída.
%% =========================================================================

:- module(relatorio, [
       mostrar_programa/0,
       mostrar_programa/1,
       mostrar_perfil/0,
       mostrar_diagnostico/0,
       exportar_programa/1
   ]).

:- use_module(usuario).
:- use_module(perfil).
:- use_module(regras).
:- use_module(filtros).
:- use_module(montagem).
:- use_module(seguranca).
:- use_module(nutricao).
:- use_module(aquecimento).
:- use_module(exercicios).
:- use_module(classificacao).

%% -------------------------------------------------------------------------
%% Utilitários de formatação
%% -------------------------------------------------------------------------

largura(78).

linha :-
    largura(N),
    forall(between(1, N, _), write('=')),
    nl.

linha_fina :-
    largura(N),
    forall(between(1, N, _), write('-')),
    nl.

titulo(Texto) :-
    nl, linha,
    format('  ~w~n', [Texto]),
    linha.

secao(Texto) :-
    nl, format('~w~n', [Texto]), linha_fina.

item(Rotulo, Valor) :-
    format('  ~w~t~28| ~w~n', [Rotulo, Valor]).

%% -------------------------------------------------------------------------
%% mostrar_programa/0 — relatório completo do perfil corrente
%% -------------------------------------------------------------------------

mostrar_programa :-
    (   perfil_completo
    ->  montar_programa(Programa),
        mostrar_programa(Programa)
    ;   campos_faltantes(F),
        format('~n[!] Perfil incompleto. Faltam: ~w~n', [F]),
        format('    Use ?- iniciar.  ou  ?- demo(Perfil).~n'),
        fail
    ).

mostrar_programa(Programa) :-
    Programa = programa(_, NomeSplit, Sessoes),
    cabecalho,
    mostrar_perfil,
    mostrar_avisos_medicos,
    mostrar_estrategia(NomeSplit),
    mostrar_substituicoes,
    mostrar_volume_planejado,
    forall(member(Sessao, Sessoes), mostrar_sessao(Sessao)),
    mostrar_volume_realizado(Programa),
    mostrar_periodizacao,
    mostrar_cardio,
    mostrar_tecnicas,
    mostrar_nutricao,
    mostrar_cooldown,
    mostrar_red_flags,
    mostrar_disclaimer.

cabecalho :-
    ( resposta(nome, Nome) -> true ; Nome = 'Atleta' ),
    titulo('SISTEMA ESPECIALISTA DE TREINAMENTO FÍSICO'),
    format('  Programa personalizado para: ~w~n', [Nome]).

%% -------------------------------------------------------------------------
%% Perfil e classificações
%% -------------------------------------------------------------------------

mostrar_perfil :-
    secao('1. PERFIL E CLASSIFICAÇÕES'),
    resposta(sexo, Sexo), resposta(idade, Idade),
    resposta(peso, Peso), resposta(altura, Altura),
    item('Sexo / Idade', Sexo-Idade),
    format('  ~w~t~28| ~wkg / ~wcm~n', ['Peso / Altura', Peso, Altura]),
    perfil_resumo(Resumo),
    memberchk(nivel-Nivel, Resumo),
    memberchk(imc-IMC, Resumo),
    memberchk(classe_imc-ClasseIMC, Resumo),
    memberchk(composicao-Composicao, Resumo),
    memberchk(recuperacao-Recup, Resumo),
    memberchk(intervalo-Intervalo, Resumo),
    memberchk(risco_articular-Risco, Resumo),
    memberchk(max_exercicios-Max, Resumo),
    item('Nível classificado', Nivel),
    format('  ~w~t~28| ~w (~w)~n', ['IMC', IMC, ClasseIMC]),
    descrever_composicao(Composicao, DescComp),
    item('Composição corporal', DescComp),
    format('  ~w~t~28| ~w (~w entre sessões do mesmo músculo)~n',
           ['Recuperação', Recup, Intervalo]),
    item('Risco articular', Risco),
    item('Máx. exercícios/sessão', Max),
    perfil_equipamentos(Equipamentos),
    item('Equipamentos liberados', Equipamentos),
    cobertura_da_base(Disponiveis, Total),
    format('  ~w~t~28| ~w de ~w exercícios~n',
           ['Base após filtros', Disponiveis, Total]).

descrever_composicao(bf(Classe, Valor), Desc) :-
    format(atom(Desc), '~w% de gordura — ~w', [Valor, Classe]).
descrever_composicao(imc(Classe, _), Desc) :-
    format(atom(Desc), 'estimada pelo IMC — ~w (BF não informado)', [Classe]).

%% -------------------------------------------------------------------------
%% Avisos médicos e de lesão
%% -------------------------------------------------------------------------

mostrar_avisos_medicos :-
    secao('2. RESTRIÇÕES ATIVAS'),
    lesoes(Lesoes),
    condicoes(Condicoes),
    (   Lesoes == [], Condicoes == []
    ->  format('  Nenhuma lesão ou condição médica declarada — \c
                acervo de exercícios sem restrições clínicas.~n')
    ;   ( Lesoes == []
        ->  item('Lesões declaradas', 'nenhuma')
        ;   item('Lesões declaradas', Lesoes) ),
        ( Condicoes == []
        ->  item('Condições médicas', 'nenhuma')
        ;   item('Condições médicas', Condicoes) ),
        forall(member(C, Condicoes), mostrar_protocolo(C))
    ).

mostrar_protocolo(Condicao) :-
    format('~n  Protocolo — ~w:~n', [Condicao]),
    forall(protocolo(Condicao, alerta, Texto),
           format('    [!] ~w~n', [Texto])),
    forall(protocolo(Condicao, recomendacao, Texto),
           format('    [+] ~w~n', [Texto])).

%% -------------------------------------------------------------------------
%% Estratégia deduzida
%% -------------------------------------------------------------------------

mostrar_estrategia(NomeSplit) :-
    secao('3. ESTRATÉGIA DEDUZIDA'),
    resposta(dias, Dias), resposta(tempo_sessao, Minutos),
    resposta(objetivo, Objetivo), resposta(foco, Foco),
    item('Split selecionado', NomeSplit),
    format('  ~w~t~28| ~w dias/semana, ~w min/sessão~n',
           ['Disponibilidade', Dias, Minutos]),
    item('Objetivo', Objetivo),
    item('Foco muscular', Foco),
    parametros(Objetivo, params(Reps, SMin, SMax, RPE, RIR, Percent, Tempo)),
    format('  ~w~t~28| ~w reps | ~w-~w séries | RPE ~w (~w RIR)~n',
           ['Parâmetros', Reps, SMin, SMax, RPE, RIR]),
    format('  ~w~t~28| ~w de 1RM | tempo ~w~n', ['', Percent, Tempo]),
    proporcao_composto(Objetivo, Prop),
    Isol is 100 - Prop,
    format('  ~w~t~28| ~w% compostos / ~w% isoladores~n',
           ['Proporção alvo', Prop, Isol]).

%% -------------------------------------------------------------------------
%% Substituições por lesão
%% -------------------------------------------------------------------------

mostrar_substituicoes :-
    secao('4. SUBSTITUIÇÕES SUGERIDAS (por lesão)'),
    substituicoes_sugeridas(Trocas),
    (   Trocas == []
    ->  format('  Nenhuma substituição necessária.~n')
    ;   forall(member(troca(Lesao, Proibido, Substituto, Motivo), Trocas),
               ( format('  [~w] ~w~n', [Lesao, Proibido]),
                 format('        -> ~w~n', [Substituto]),
                 format('           ~w~n', [Motivo])
               ))
    ).

%% -------------------------------------------------------------------------
%% Volume planejado (alvo) por grupo
%% -------------------------------------------------------------------------

mostrar_volume_planejado :-
    secao('5. VOLUME SEMANAL ALVO (séries por grupo)'),
    perfil_nivel(Nivel),
    volume_base(Nivel, Base),
    perfil_ajuste_volume(Fator),
    FatorArred is round(Fator * 100) / 100,
    format('  Base do nível ~w: ~w séries | multiplicador aplicado: ~w~n~n',
           [Nivel, Base, FatorArred]),
    forall(( grupo_muscular(G), perfil_volume_semanal(G, V) ),
           format('  ~w~t~20| ~w séries/semana~n', [G, V])).

%% -------------------------------------------------------------------------
%% Sessões
%% -------------------------------------------------------------------------

mostrar_sessao(sessao_montada(Ordem, Nome, cardio, Recomendacao, _)) :-
    !,
    secao_sessao(Ordem, Nome),
    format('  Sessão de recuperação ativa: ~w~n', [Recomendacao]).

mostrar_sessao(sessao_montada(Ordem, Nome, musculacao, Aquecimento, Prescricoes)) :-
    secao_sessao(Ordem, Nome),
    mostrar_aquecimento(Aquecimento),
    format('~n  TREINO~n'),
    format('  ~w~t~5| ~w~t~40| ~w~t~52| ~w~t~64| ~w~t~74| ~w~n',
           ['#', 'Exercício', 'Sér.xReps', 'RPE', 'Descanso', 'Tempo']),
    forall(nth1(I, Prescricoes, P), mostrar_prescricao(I, P)),
    format('~n  Dicas de execução:~n'),
    forall(member(prescricao(NomeEx, _, _, _, _, _, _, _, Dica), Prescricoes),
           format('    - ~w: ~w~n', [NomeEx, Dica])).

secao_sessao(Ordem, Nome) :-
    nl, linha_fina,
    format('  SESSÃO ~w — ~w~n', [Ordem, Nome]),
    linha_fina.

mostrar_aquecimento(aquecimento(Segmento, Fases, Total)) :-
    format('~n  AQUECIMENTO RAMP (~w) — ~w minutos~n', [Segmento, Total]),
    forall(member(fase(Fase, Desc, Min), Fases),
           format('    ~w~t~14| ~w min — ~w~n', [Fase, Min, Desc])).

mostrar_prescricao(I, prescricao(Nome, _, _, Series, Reps, RPE, Descanso, Tempo, _)) :-
    format(atom(SxR), '~wx~w', [Series, Reps]),
    format('  ~w~t~5| ~w~t~40| ~w~t~52| ~w~t~64| ~w~t~74| ~w~n',
           [I, Nome, SxR, RPE, Descanso, Tempo]).

%% -------------------------------------------------------------------------
%% Verificação de volume realizado
%% -------------------------------------------------------------------------

mostrar_volume_realizado(Programa) :-
    secao('6. VERIFICAÇÃO — ALVO vs. PRESCRITO (séries/semana)'),
    volume_realizado(Programa, Volumes),
    format('  ~w~t~20| ~w~t~30| ~w~t~42| ~w~n',
           ['Grupo', 'Alvo', 'Prescrito', 'Situação']),
    forall(member(Grupo-Series, Volumes),
           ( perfil_volume_semanal(Grupo, Alvo),
             avaliar_volume(Series, Alvo, Avaliacao),
             format('  ~w~t~20| ~w~t~30| ~w~t~42| ~w~n',
                    [Grupo, Alvo, Series, Avaliacao])
           )),
    format('~n  O alvo já embute idade, composição corporal e foco muscular.~n'),
    format('  Diferenças para baixo são esperadas quando o tempo por sessão~n'),
    format('  ou o acervo de equipamentos limitam o número de exercícios.~n').

%% avaliar_volume(+Prescrito, +Alvo, -Situacao)
%% Tolerância de +/-2 séries em torno do alvo individualizado.
avaliar_volume(S, Alvo, 'abaixo do alvo') :- S < Alvo - 2, !.
avaliar_volume(S, Alvo, 'acima do alvo')  :- S > Alvo + 2, !.
avaliar_volume(_, _,    'dentro do alvo').

%% -------------------------------------------------------------------------
%% Periodização, cardio, técnicas
%% -------------------------------------------------------------------------

mostrar_periodizacao :-
    secao('7. PERIODIZAÇÃO E PROGRESSÃO'),
    perfil_nivel(Nivel),
    periodizacao(Nivel, Frequencia, Estrategia),
    item('Deload', Frequencia),
    item('Estratégia de deload', Estrategia),
    format('~n  Mesociclo de 4 semanas:~n'),
    forall(progressao_mesociclo(Semana, RPE, Percent, Descricao),
           format('    Semana ~w: ~w | volume ~w% | ~w~n',
                  [Semana, RPE, Percent, Descricao])),
    nl,
    regra_progressao(RP), format('  Progressão: ~w~n', [RP]),
    regra_estagnacao(RE), format('  Estagnação: ~w~n', [RE]).

mostrar_cardio :-
    secao('8. CARDIO INTEGRADO'),
    resposta(objetivo, Objetivo),
    cardio(Objetivo, Tipo, Frequencia, Duracao, Quando),
    item('Tipo', Tipo),
    item('Frequência', Frequencia),
    item('Duração', Duracao),
    item('Quando', Quando),
    format('~n  [!] HIIT não deve ser feito no mesmo dia do treino de pernas.~n').

mostrar_tecnicas :-
    perfil_nivel(Nivel),
    (   memberchk(Nivel, [intermediario, avancado, elite])
    ->  secao('9. TÉCNICAS AVANÇADAS DE INTENSIDADE'),
        format('  Usar com parcimônia: 1 a 2 exercícios por treino.~n~n'),
        forall(tecnica_intensidade(Tecnica, Como, Quando, Exemplo),
               ( format('  ~w~n', [Tecnica]),
                 format('    Como:    ~w~n', [Como]),
                 format('    Quando:  ~w~n', [Quando]),
                 format('    Exemplo: ~w~n~n', [Exemplo])
               ))
    ;   true
    ).

%% -------------------------------------------------------------------------
%% Nutrição
%% -------------------------------------------------------------------------

mostrar_nutricao :-
    secao('10. NUTRIÇÃO, SONO E HIDRATAÇÃO'),
    resposta(peso, Peso),
    plano_nutricional(Peso, plano(_, Ajuste, Alvos)),
    item('Calorias', Ajuste),
    format('~n  Macronutrientes para ~wkg:~n', [Peso]),
    forall(member(alvo(Macro, Min, Max, Obs), Alvos),
           format('    ~w~t~16| ~w a ~wg/dia — ~w~n', [Macro, Min, Max, Obs])),
    format('~n  Timing:~n'),
    forall(timing(Momento, Rec),
           format('    ~w~t~26| ~w~n', [Momento, Rec])),
    format('~n  Sono:~n'),
    forall(sono(Aspecto, Rec),
           format('    ~w~t~16| ~w~n', [Aspecto, Rec])),
    hidratacao_diaria(Peso, faixa(HMin, HMax)),
    format('~n  Hidratação:~n'),
    format('    ~w~t~26| ~w a ~wml~n', ['Ao longo do dia', HMin, HMax]),
    forall(hidratacao(Momento, Rec),
           format('    ~w~t~26| ~w~n', [Momento, Rec])).

%% -------------------------------------------------------------------------
%% Volta à calma e segurança
%% -------------------------------------------------------------------------

mostrar_cooldown :-
    secao('11. VOLTA À CALMA'),
    cooldown(Etapas),
    forall(member(etapa(Nome, Desc, Duracao), Etapas),
           format('  ~w~t~26| ~w (~w)~n', [Nome, Desc, Duracao])),
    format('~n  Alongamentos por grupo:~n'),
    forall(alongamento(Grupo, Desc),
           format('    ~w~t~16| ~w~n', [Grupo, Desc])).

mostrar_red_flags :-
    secao('12. RED FLAGS — QUANDO PARAR O TREINO'),
    forall(red_flag(Sinal, Acao),
           ( format('  ~w~n', [Sinal]),
             format('    -> ~w~n', [Acao])
           )).

mostrar_disclaimer :-
    secao('AVISO'),
    disclaimer(Linhas),
    forall(member(L, Linhas), format('  ~w~n', [L])),
    nl, linha.

%% -------------------------------------------------------------------------
%% Diagnóstico — por que cada exercício entrou ou saiu
%% -------------------------------------------------------------------------

mostrar_diagnostico :-
    titulo('DIAGNÓSTICO DA FILTRAGEM'),
    forall(grupo_muscular(Grupo), diagnosticar_grupo(Grupo)),
    cobertura_da_base(D, T),
    format('~nTotal disponível: ~w de ~w exercícios.~n', [D, T]).

diagnosticar_grupo(Grupo) :-
    exercicios_disponiveis(Grupo, Disponiveis),
    exercicios_removidos(Grupo, Removidos),
    format('~n~w~n', [Grupo]),
    forall(member(ex(_, Nome, _, Tipo, _, Equip, _), Disponiveis),
           format('   [ok]  ~w~t~40| (~w, ~w)~n', [Nome, Tipo, Equip])),
    forall(member(removido(Nome, Motivo), Removidos),
           format('   [out] ~w~t~40| ~w~n', [Nome, Motivo])).

%% -------------------------------------------------------------------------
%% exportar_programa(+Arquivo) — grava o relatório em texto.
%% -------------------------------------------------------------------------

exportar_programa(Arquivo) :-
    montar_programa(Programa),
    with_output_to(string(Texto), mostrar_programa(Programa)),
    setup_call_cleanup(
        open(Arquivo, write, Stream, [encoding(utf8)]),
        write(Stream, Texto),
        close(Stream)),
    format('~nRelatório exportado para: ~w~n', [Arquivo]).
