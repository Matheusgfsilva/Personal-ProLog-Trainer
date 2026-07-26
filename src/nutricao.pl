%% -*- mode: prolog; coding: utf-8 -*-
%% =========================================================================
%% MÓDULO: nutricao
%% Parte IX — framework nutricional, timing, sono e hidratação.
%% As faixas por kg são convertidas em gramas absolutas usando o peso.
%% =========================================================================

:- module(nutricao, [
       macro/5,
       calorias/2,
       plano_nutricional/2,
       timing/2,
       sono/2,
       hidratacao_diaria/2,
       hidratacao/2
   ]).

:- use_module(usuario, [resposta/2]).

objetivo_corrente(Objetivo) :- resposta(objetivo, Objetivo).

%% -------------------------------------------------------------------------
%% macro(?Objetivo, ?Macro, ?MinPorKg, ?MaxPorKg, ?Observacao)
%% -------------------------------------------------------------------------

macro(hipertrofia,   proteina,     1.6, 2.2, '4-6 refeições de 25-40g').
macro(hipertrofia,   carboidrato,  4.0, 6.0, 'Concentrar em torno do treino').
macro(hipertrofia,   gordura,      0.8, 1.2, 'Priorizar fontes insaturadas').

macro(forca,         proteina,     1.6, 2.2, '4-6 refeições ao longo do dia').
macro(forca,         carboidrato,  4.0, 6.0, 'Suporte para sessões de alta intensidade').
macro(forca,         gordura,      0.8, 1.2, 'Suporte hormonal').

macro(emagrecimento, proteina,     2.0, 2.4, '4-6 refeições de 30-40g (saciedade)').
macro(emagrecimento, carboidrato,  2.0, 3.0, 'Priorizar no pré e pós-treino').
macro(emagrecimento, gordura,      0.8, 1.0, 'Não descer abaixo de 0.8g/kg').

macro(resistencia,   proteina,     1.4, 1.8, '3-5 refeições').
macro(resistencia,   carboidrato,  5.0, 7.0, 'Principal substrato energético').
macro(resistencia,   gordura,      0.8, 1.2, 'Fontes de absorção lenta').

macro(saude_geral,   proteina,     1.4, 1.8, '3-5 refeições').
macro(saude_geral,   carboidrato,  3.0, 5.0, 'Preferir integrais e fibras').
macro(saude_geral,   gordura,      0.8, 1.2, 'Priorizar mono e poli-insaturadas').

%% calorias(?Objetivo, ?Ajuste)
calorias(hipertrofia,   'Superávit de +300 a +500 kcal sobre o TDEE').
calorias(forca,         'Superávit leve de +200 a +300 kcal sobre o TDEE').
calorias(emagrecimento, 'Déficit de -300 a -500 kcal sobre o TDEE').
calorias(resistencia,   'Manutenção (TDEE), com carboidrato periodizado').
calorias(saude_geral,   'Manutenção (TDEE)').

%% -------------------------------------------------------------------------
%% plano_nutricional(+Peso, -Plano)
%% Plano = plano(AjusteCalorico, [alvo(Macro, MinG, MaxG, Obs), ...])
%% -------------------------------------------------------------------------

plano_nutricional(Peso, plano(Objetivo, Ajuste, Alvos)) :-
    nonvar(Peso),
    objetivo_corrente(Objetivo),
    calorias(Objetivo, Ajuste),
    findall(alvo(Macro, MinG, MaxG, Obs),
            ( macro(Objetivo, Macro, MinKg, MaxKg, Obs),
              MinG is round(MinKg * Peso),
              MaxG is round(MaxKg * Peso)
            ),
            Alvos).

%% -------------------------------------------------------------------------
%% timing(?Momento, ?Recomendacao)
%% -------------------------------------------------------------------------

timing('1-2h antes do treino',
       'Refeição com carboidrato complexo + proteína (ex.: arroz e frango)').
timing('Durante o treino',
       'Água; acima de 90min, bebida com eletrólitos').
timing('Até 2h após o treino',
       'Proteína de rápida absorção + carboidrato (ex.: whey e banana)').
timing('Antes de dormir',
       'Proteína de absorção lenta (ex.: caseína ou queijo cottage)').

%% -------------------------------------------------------------------------
%% sono(?Aspecto, ?Recomendacao)
%% -------------------------------------------------------------------------

sono('Duração',     '7-9 horas por noite — abaixo de 6h a síntese proteica cai até 30%').
sono('Consistência','Dormir e acordar nos mesmos horários regula o ciclo circadiano').
sono('Qualidade',   'Quarto escuro e fresco (18-21°C) — o GH é liberado no sono profundo').
sono('Pré-sono',    'Sem telas 1h antes e sem cafeína nas 8h anteriores').

%% -------------------------------------------------------------------------
%% hidratacao_diaria(+Peso, -FaixaEmMl)
%% -------------------------------------------------------------------------

hidratacao_diaria(Peso, faixa(Min, Max)) :-
    Min is round(35 * Peso),
    Max is round(40 * Peso).

hidratacao('Durante o treino', '200-300ml a cada 15-20 minutos').
hidratacao('Pós-treino',       'Repor cerca de 150% do peso perdido em suor').
