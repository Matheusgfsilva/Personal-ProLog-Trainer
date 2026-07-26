%% -*- mode: prolog; coding: utf-8 -*-
%% =========================================================================
%% MÓDULO: perfis
%% Perfis de exemplo — permitem rodar o sistema sem interação, o que serve
%% para demonstração, para os testes automatizados e para preencher o
%% formulário da interface web com um clique.
%%
%% Cada perfil foi escolhido para exercitar um caminho diferente do motor:
%% ver a coluna "cenário" no README.
%% =========================================================================

:- module(perfis, [
       perfil_exemplo/2
   ]).

perfil_exemplo(iniciante, [
        nome-'Davi', sexo-masculino, idade-22, peso-72, altura-178,
        bf-nao_sei, tempo_treino-nunca, dias-3, tempo_sessao-60,
        objetivo-hipertrofia, lesao-[nenhuma], condicao-[nenhuma],
        foco-nenhum, equipamento-academia_completa, horario-manha ]).

perfil_exemplo(intermediario, [
        nome-'Marina', sexo-feminino, idade-29, peso-63, altura-166,
        bf-24, tempo_treino-de_6m_a_2a, dias-4, tempo_sessao-75,
        objetivo-hipertrofia, lesao-[nenhuma], condicao-[nenhuma],
        foco-gluteos, equipamento-academia_completa, horario-tarde ]).

perfil_exemplo(avancado, [
        nome-'Rafael', sexo-masculino, idade-34, peso-88, altura-181,
        bf-13, tempo_treino-de_2a_a_5a, dias-6, tempo_sessao-90,
        objetivo-hipertrofia, lesao-[nenhuma], condicao-[nenhuma],
        foco-costas, equipamento-academia_completa, horario-noite ]).

perfil_exemplo(lesionado, [
        nome-'Carla', sexo-feminino, idade-41, peso-70, altura-160,
        bf-30, tempo_treino-de_6m_a_2a, dias-4, tempo_sessao-60,
        objetivo-emagrecimento, lesao-[ombro, lombar], condicao-[nenhuma],
        foco-nenhum, equipamento-academia_completa, horario-manha ]).

perfil_exemplo(clinico, [
        nome-'Antônio', sexo-masculino, idade-68, peso-95, altura-172,
        bf-nao_sei, tempo_treino-nunca, dias-3, tempo_sessao-45,
        objetivo-saude_geral, lesao-[joelho], condicao-[hipertensao, cardiopatia],
        foco-nenhum, equipamento-academia_completa, horario-manha ]).

perfil_exemplo(casa, [
        nome-'Lucas', sexo-masculino, idade-26, peso-80, altura-175,
        bf-18, tempo_treino-de_6m_a_2a, dias-5, tempo_sessao-45,
        objetivo-emagrecimento, lesao-[nenhuma], condicao-[nenhuma],
        foco-abdomen, equipamento-peso_corporal, horario-noite ]).

perfil_exemplo(elite, [
        nome-'Bruna', sexo-feminino, idade-31, peso-58, altura-162,
        bf-17, tempo_treino-mais_de_5_anos, dias-6, tempo_sessao-120,
        objetivo-forca, lesao-[nenhuma], condicao-[nenhuma],
        foco-pernas, equipamento-academia_completa, horario-tarde ]).
