%% -*- mode: prolog; coding: utf-8 -*-
%% =========================================================================
%% MÓDULO: seguranca
%% Parte XI do documento — protocolos de segurança, restrições médicas e
%% red flags. Também expõe as regras que EXCLUEM exercícios por condição
%% clínica (diferentes das contraindicações por lesão, que vivem na base).
%% =========================================================================

:- module(seguranca, [
       protocolo/3,
       restricao_parametro/2,
       contraindicado_por_condicao/2,
       preferencia_por_condicao/2,
       ajuste_aquecimento_condicao/2,
       red_flag/2,
       disclaimer/1
   ]).

:- use_module(exercicios, [
       exercicio_isometrico/1,
       exercicio_overhead/1,
       exercicio_axial/1
   ]).

%% -------------------------------------------------------------------------
%% protocolo(?Condicao, ?Severidade, ?Orientacao)
%% Severidade: alerta (evitar/cuidado) | recomendacao (fazer)
%% -------------------------------------------------------------------------

protocolo(hipertensao, alerta,
          'Evitar manobra de Valsalva prolongada (prender a respiração sob carga)').
protocolo(hipertensao, alerta,
          'Evitar isometrias acima de 30 segundos — elevam a PA de forma aguda').
protocolo(hipertensao, recomendacao,
          'Preferir séries moderadas (8-12 reps) com respiração contínua').
protocolo(hipertensao, recomendacao,
          'Aferir a PA antes do treino; não treinar com PAS > 160 ou PAD > 100').
protocolo(hipertensao, recomendacao,
          'Aeróbico moderado é benéfico — reduz a PA em 5-7 mmHg').

protocolo(diabetes_tipo2, alerta,
          'Risco de hipoglicemia durante treinos intensos').
protocolo(diabetes_tipo2, recomendacao,
          'Treinar 1-3h após uma refeição — nunca em jejum').
protocolo(diabetes_tipo2, recomendacao,
          'Manter fonte de carboidrato rápido acessível (suco, gel)').
protocolo(diabetes_tipo2, recomendacao,
          'Monitorar a glicemia pré-treino (ideal: 100-250 mg/dL)').
protocolo(diabetes_tipo2, recomendacao,
          'Não treinar com glicemia abaixo de 100 ou acima de 300 mg/dL').

protocolo(cardiopatia, alerta,
          'OBRIGATÓRIO obter liberação médica antes de iniciar').
protocolo(cardiopatia, alerta,
          'Limitar a intensidade a 70% da FC máxima').
protocolo(cardiopatia, alerta,
          'Evitar falha muscular — manter sempre 3 ou mais RIR').
protocolo(cardiopatia, alerta,
          'Evitar exercícios com os braços acima da cabeça por tempo prolongado').
protocolo(cardiopatia, recomendacao,
          'Monitorar a frequência cardíaca com smartwatch ou cinta').
protocolo(cardiopatia, recomendacao,
          'Preferir máquinas — mais seguras em caso de mal-estar').

protocolo(asma, alerta,
          'Ambientes frios e secos podem desencadear broncoespasmo').
protocolo(asma, recomendacao,
          'Aquecimento extenso, de no mínimo 15 minutos').
protocolo(asma, recomendacao,
          'Manter o broncodilatador acessível durante o treino').
protocolo(asma, recomendacao,
          'Preferir treino intervalado a cardio contínuo intenso').

protocolo(artrite, alerta,
          'Evitar carga pesada nas articulações afetadas').
protocolo(artrite, recomendacao,
          'Aquecimento prolongado (15min) com foco em mobilidade').
protocolo(artrite, recomendacao,
          'Preferir máquinas — trajetória guiada e menor estresse articular').
protocolo(artrite, recomendacao,
          'Trabalhar em amplitude controlada, sem forçar os extremos').

%% -------------------------------------------------------------------------
%% restricao_parametro(?Condicao, ?Restricao)
%% Ajustes que o motor aplica sobre os parâmetros de intensidade.
%% -------------------------------------------------------------------------

restricao_parametro(cardiopatia, rir_minimo(3)).
restricao_parametro(cardiopatia, rpe_maximo(7)).
restricao_parametro(hipertensao, reps_minimas(8)).
restricao_parametro(artrite,     rpe_maximo(8)).

%% -------------------------------------------------------------------------
%% contraindicado_por_condicao(+Condicao, +NomeDoExercicio)
%% Regras de exclusão derivadas dos protocolos acima.
%% -------------------------------------------------------------------------

%% Isometrias sustentadas elevam a PA — fora para hipertensos.
contraindicado_por_condicao(hipertensao, Nome) :-
    exercicio_isometrico(Nome).
%% Carga axial pesada favorece a manobra de Valsalva.
contraindicado_por_condicao(hipertensao, Nome) :-
    exercicio_axial(Nome).
%% Braços acima da cabeça sob carga — fora para cardiopatas.
contraindicado_por_condicao(cardiopatia, Nome) :-
    exercicio_overhead(Nome).
%% Carga axial pesada também sai em cardiopatia (pico pressórico).
contraindicado_por_condicao(cardiopatia, Nome) :-
    exercicio_axial(Nome).
%% Artrite: evitar carga axial pesada sobre as articulações.
contraindicado_por_condicao(artrite, Nome) :-
    exercicio_axial(Nome).

%% -------------------------------------------------------------------------
%% preferencia_por_condicao(+Condicao, -Equipamento)
%% Equipamento priorizado na ordenação da sessão.
%% -------------------------------------------------------------------------

preferencia_por_condicao(cardiopatia, maquina).
preferencia_por_condicao(artrite,     maquina).

%% -------------------------------------------------------------------------
%% ajuste_aquecimento_condicao(+Condicao, -MinutosExtras)
%% -------------------------------------------------------------------------

ajuste_aquecimento_condicao(asma,    5).
ajuste_aquecimento_condicao(artrite, 5).

%% -------------------------------------------------------------------------
%% red_flag(?Sinal, ?Acao) — quando interromper o treino (11.1)
%% -------------------------------------------------------------------------

red_flag('Dor aguda ou lancinante durante o exercício',
         'PARAR imediatamente. Gelo e repouso. Procurar médico se persistir.').
red_flag('Tontura ou escurecimento da visão',
         'PARAR. Sentar e hidratar. Pode ser queda de pressão ou hipoglicemia.').
red_flag('Dor no peito ou falta de ar desproporcional',
         'EMERGÊNCIA MÉDICA. Acionar o SAMU (192).').
red_flag('Formigamento ou dormência nos membros',
         'PARAR. Possível compressão nervosa. Procurar ortopedista.').
red_flag('Dor que persiste por mais de 72h após o treino',
         'Possível lesão. Repouso e avaliação médica.').
red_flag('Inchaço articular significativo',
         'Possível lesão ligamentar ou meniscal. Gelo e avaliação médica.').

%% -------------------------------------------------------------------------
%% disclaimer(-Texto)
%% -------------------------------------------------------------------------

disclaimer(
[ 'Este sistema é uma ferramenta EDUCACIONAL desenvolvida para a disciplina',
  'de Lógica / Inteligência Artificial (Prolog). NÃO substitui a orientação de:',
  '  - Médico, para avaliação de saúde e liberação para exercícios;',
  '  - Educador Físico (CREF), para prescrição individualizada;',
  '  - Nutricionista (CRN), para orientação alimentar.',
  'Consulte profissionais de saúde antes de iniciar qualquer programa.' ]).
