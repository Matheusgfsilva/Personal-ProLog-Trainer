%% -*- mode: prolog; coding: utf-8 -*-
%% =========================================================================
%% MÓDULO: exercicios
%% Base de conhecimento estática — 92 exercícios
%% (86 fundamentais da Parte IV + 6 variações contextuais).
%%
%% exercicio(+Id, ?Nome, ?Grupo, ?Secundarios, ?Tipo, ?Dificuldade,
%%           ?Equipamento, ?Contraindicacoes, ?Dica)
%%
%%   Id             — inteiro, identificador estável (corresponde à Parte IV
%%                    do documento do sistema)
%%   Nome           — átomo com o nome de exibição
%%   Grupo          — músculo primário (ver grupo_muscular/1)
%%   Secundarios    — lista de músculos auxiliares
%%   Tipo           — composto | isolador
%%   Dificuldade    — iniciante | intermediario | avancado
%%   Equipamento    — barra | halteres | maquina | cabo | corpo
%%   Contraindicacoes — lista de lesões que proíbem o exercício
%%   Dica           — orientação de execução
%% =========================================================================

:- module(exercicios, [
       exercicio/9,
       grupo_muscular/1,
       grupo_de_membro_inferior/1,
       tipo_exercicio/1,
       nivel_equipamento/2,
       dificuldade_maxima_equipamento/2,
       exercicio_isometrico/1,
       exercicio_overhead/1,
       exercicio_axial/1,
       substituicao/4,
       total_exercicios/1
   ]).

%% -------------------------------------------------------------------------
%% Domínios
%% -------------------------------------------------------------------------

grupo_muscular(peito).
grupo_muscular(costas).
grupo_muscular(ombros).
grupo_muscular(quadriceps).
grupo_muscular(posteriores).
grupo_muscular(gluteos).
grupo_muscular(biceps).
grupo_muscular(triceps).
grupo_muscular(abdomen).
grupo_muscular(panturrilha).
grupo_muscular(antebraco).

grupo_de_membro_inferior(quadriceps).
grupo_de_membro_inferior(posteriores).
grupo_de_membro_inferior(gluteos).
grupo_de_membro_inferior(panturrilha).

tipo_exercicio(composto).
tipo_exercicio(isolador).

%% nivel_equipamento(+PerfilDeEquipamento, -EquipamentosLiberados)
%% Deriva do quadro da P14: cada perfil libera um subconjunto do acervo.
nivel_equipamento(academia_completa, [barra, halteres, maquina, cabo, corpo]).
nivel_equipamento(casa_com_halteres, [halteres, corpo]).
nivel_equipamento(casa_basico,       [halteres, corpo]).
nivel_equipamento(peso_corporal,     [corpo]).

%% dificuldade_maxima_equipamento(+Perfil, -DificuldadesAceitas)
%% "Casa básico" pressupõe halteres leves: exercícios avançados que dependem
%% de carga alta ou implementos específicos ficam de fora.
dificuldade_maxima_equipamento(casa_basico, [iniciante, intermediario]).
dificuldade_maxima_equipamento(academia_completa, [iniciante, intermediario, avancado]).
dificuldade_maxima_equipamento(casa_com_halteres, [iniciante, intermediario, avancado]).
dificuldade_maxima_equipamento(peso_corporal,     [iniciante, intermediario, avancado]).

%% -------------------------------------------------------------------------
%% Marcadores usados pelas restrições médicas (Parte XI)
%% -------------------------------------------------------------------------

%% Isometrias sustentadas elevam a pressão arterial de forma aguda.
exercicio_isometrico('Wall sit').
exercicio_isometrico('Prancha frontal').
exercicio_isometrico('Prancha lateral').

%% Braços acima da cabeça por período prolongado — evitar em cardiopatia.
exercicio_overhead('Desenvolvimento militar').
exercicio_overhead('Desenvolvimento halteres').
exercicio_overhead('Arnold press').
exercicio_overhead('Overhead cable extension').
exercicio_overhead('Tríceps francês').
exercicio_overhead('Extensão unilateral').

%% Carga axial sobre a coluna — evitar em hipertensão (Valsalva) e artrite.
exercicio_axial('Agachamento livre').
exercicio_axial('Good morning').
exercicio_axial('Stiff (romeno)').
exercicio_axial('Sumo deadlift').
exercicio_axial('Remada curvada barra').

%% -------------------------------------------------------------------------
%% Tabela de substituições por lesão (P11)
%% substituicao(?Lesao, ?Proibido, ?Substituto, ?Motivo)
%% -------------------------------------------------------------------------

substituicao(ombro, 'Desenvolvimento militar', 'Landmine press',
             'Ângulo de ~60° reduz o impingement subacromial').
substituicao(ombro, 'Supino reto barra', 'Floor press',
             'Limita a amplitude na posição glenoumeral vulnerável').
substituicao(ombro, 'Mergulho (dip)', 'Tríceps corda',
             'Elimina extensão + rotação interna sob carga').
substituicao(ombro, 'Elevação frontal', 'Face pull',
             'Fortalece rotadores externos em vez de comprimir a face anterior').
substituicao(ombro, 'Pull-up (barra fixa)', 'Pulldown cabo',
             'Pegada neutra/fechada reduz a abdução do úmero').

substituicao(joelho, 'Agachamento livre', 'Agachamento goblet',
             'Amplitude limitada a ~90° reduz o estresse patelofemoral').
substituicao(joelho, 'Cadeira extensora', 'Leg press 45°',
             'Cadeia cinética fechada gera menos cisalhamento tibial').
substituicao(joelho, 'Agachamento búlgaro', 'Wall sit',
             'Isometria elimina o cisalhamento do movimento').
substituicao(joelho, 'Passada (lunge)', 'Step-up',
             'Amplitude controlada e menor carga unilateral').

substituicao(lombar, 'Sumo deadlift', 'Hip thrust',
             'Extensão de quadril sem compressão espinal').
substituicao(lombar, 'Agachamento livre', 'Agachamento goblet',
             'Carga anterior mantém a lombar neutra').
%% O documento sugere "stiff com halteres leve", mas qualquer dobradiça de
%% quadril com carga ainda solicita a lombar: a alternativa consistente com
%% a própria base é a extensão de quadril sem compressão espinal.
substituicao(lombar, 'Good morning', 'Hip thrust',
             'Extensão de quadril com a coluna apoiada, sem carga axial').
substituicao(lombar, 'Remada curvada barra', 'Remada apoiada no peito',
             'O banco sustenta o tronco').
substituicao(lombar, 'Crunch', 'Dead bug',
             'Trabalho de antiextensão sem flexão espinal repetitiva').

substituicao(quadril, 'Sumo deadlift', 'Leg press 45°',
             'Pés juntos reduzem a demanda de abdução').
substituicao(quadril, 'Abdução máquina', 'Elevação pélvica',
             'Resistência leve em vez de carga alta em abdução').

substituicao(cotovelo, 'Rosca scott', 'Rosca martelo',
             'Pegada neutra reduz a tensão no tendão comum').
substituicao(cotovelo, 'Tríceps francês', 'Tríceps corda',
             'Pegada neutra e carga menor sobre o cotovelo').
substituicao(cotovelo, 'Tríceps testa', 'Tríceps corda',
             'Elimina a compressão na extensão sob carga').

substituicao(punho, 'Rosca direta barra', 'Rosca barra EZ',
             'Barra angulada respeita o desvio natural do punho').
substituicao(punho, 'Supino reto barra', 'Supino inclinado halteres',
             'Pegada neutra/livre alivia o punho').
substituicao(punho, 'Push-up diamante', 'Close-grip push-up',
             'Menor extensão do punho em apoio').

%% -------------------------------------------------------------------------
%% 4.1 PEITO
%% -------------------------------------------------------------------------
exercicio(1, 'Supino reto barra', peito, [triceps, ombros], composto, intermediario, barra, [ombro, punho],
          'Arco escapular, cotovelos a 45°, tocar o peito').
exercicio(2, 'Supino inclinado halteres', peito, [triceps, ombros], composto, iniciante, halteres, [ombro],
          'Banco a 30-45°, controlar a descida').
exercicio(3, 'Supino declinado', peito, [triceps], composto, intermediario, barra, [lombar],
          'Banco a -15°, foco no peitoral inferior').
exercicio(4, 'Crossover cabo', peito, [], isolador, iniciante, cabo, [ombro],
          'Cabos na altura do ombro, cruzar à frente').
exercicio(5, 'Crucifixo halteres', peito, [], isolador, iniciante, halteres, [ombro],
          'Cotovelos levemente flexionados, arco amplo').
exercicio(6, 'Floor press', peito, [triceps], composto, iniciante, halteres, [],
          'Deitado no chão — a amplitude reduzida protege o ombro').
exercicio(7, 'Flexão de braços', peito, [triceps, abdomen], composto, iniciante, corpo, [],
          'Corpo reto, descer até o peito quase tocar o solo').
exercicio(8, 'Landmine press', peito, [ombros], composto, iniciante, barra, [],
          'Barra em ângulo, empurrar com uma mão').
exercicio(9, 'Cable fly low-to-high', peito, [ombros], isolador, iniciante, cabo, [ombro],
          'Cabos baixos, subir em arco até a altura dos olhos').
exercicio(10, 'Push-up diamante', peito, [triceps], composto, intermediario, corpo, [punho],
          'Mãos juntas formando um diamante').

%% -------------------------------------------------------------------------
%% 4.2 COSTAS
%% -------------------------------------------------------------------------
exercicio(11, 'Puxada frontal', costas, [biceps, antebraco], composto, iniciante, maquina, [],
          'Puxar até a clavícula, retraindo as escápulas').
exercicio(12, 'Remada curvada barra', costas, [biceps, abdomen], composto, intermediario, barra, [lombar],
          'Tronco a 45°, puxar até o umbigo').
exercicio(13, 'Remada unilateral halter', costas, [biceps], composto, iniciante, halteres, [],
          'Uma mão no banco, puxar o cotovelo para cima e para trás').
exercicio(14, 'Remada cavaleiro (T-bar)', costas, [biceps], composto, intermediario, barra, [lombar],
          'Pegada neutra, puxar até o peito').
exercicio(15, 'Pulldown cabo', costas, [biceps], composto, iniciante, cabo, [],
          'Variação da puxada com pegada fechada ou neutra').
exercicio(16, 'Remada baixa cabo', costas, [biceps], composto, iniciante, cabo, [lombar],
          'Sentar ereto, puxar até o abdômen').
exercicio(17, 'Pull-up (barra fixa)', costas, [biceps, abdomen], composto, avancado, corpo, [ombro],
          'Pegada pronada na largura dos ombros, subir até o queixo').
exercicio(18, 'Chin-up', costas, [biceps], composto, intermediario, corpo, [ombro],
          'Pegada supinada — maior ativação do bíceps').
exercicio(19, 'Remada apoiada no peito', costas, [biceps], composto, iniciante, halteres, [],
          'Banco inclinado com o peito apoiado — elimina o estresse lombar').
exercicio(20, 'Straight-arm pulldown', costas, [], isolador, iniciante, cabo, [],
          'Braços estendidos, puxar a barra até as coxas').

%% -------------------------------------------------------------------------
%% 4.3 OMBROS
%% -------------------------------------------------------------------------
exercicio(21, 'Desenvolvimento militar', ombros, [triceps], composto, intermediario, barra, [ombro],
          'Em pé, da clavícula até acima da cabeça').
exercicio(22, 'Desenvolvimento halteres', ombros, [triceps], composto, iniciante, halteres, [ombro],
          'Sentado, da altura das orelhas até a extensão').
exercicio(23, 'Arnold press', ombros, [triceps], composto, intermediario, halteres, [ombro],
          'Rotação dos punhos durante o movimento, sentado').
exercicio(24, 'Elevação lateral', ombros, [], isolador, iniciante, halteres, [],
          'Cotovelos levemente flexionados, subir até 90°').
exercicio(25, 'Elevação frontal', ombros, [], isolador, iniciante, halteres, [ombro],
          'Braços estendidos, subir até a altura dos olhos').
exercicio(26, 'Face pull', ombros, [costas], isolador, iniciante, cabo, [],
          'Corda na altura do rosto, puxar e abrir').
exercicio(27, 'Encolhimento (trapézio)', ombros, [], isolador, iniciante, halteres, [],
          'Subir os ombros e segurar 1s no topo').
exercicio(28, 'Cable lateral raise', ombros, [], isolador, iniciante, cabo, [],
          'Cabo baixo — tensão constante em toda a amplitude').
exercicio(29, 'Reverse pec deck', ombros, [costas], isolador, iniciante, maquina, [],
          'De frente para a máquina, abrir os braços').

%% -------------------------------------------------------------------------
%% 4.4 QUADRÍCEPS
%% -------------------------------------------------------------------------
exercicio(30, 'Agachamento livre', quadriceps, [gluteos, abdomen], composto, intermediario, barra, [joelho, lombar],
          'Barra nas costas, descer até a paralela').
exercicio(31, 'Leg press 45°', quadriceps, [gluteos], composto, iniciante, maquina, [],
          'Pés na largura dos ombros, descida controlada').
exercicio(32, 'Hack squat', quadriceps, [gluteos], composto, intermediario, maquina, [joelho],
          'Costas apoiadas, ênfase no quadríceps').
exercicio(33, 'Cadeira extensora', quadriceps, [], isolador, iniciante, maquina, [joelho],
          'Extensão completa, contrair no topo').
exercicio(34, 'Agachamento búlgaro', quadriceps, [gluteos], composto, intermediario, halteres, [joelho],
          'Pé de trás elevado, descida controlada').
exercicio(35, 'Agachamento goblet', quadriceps, [abdomen, gluteos], composto, iniciante, halteres, [],
          'Halter à frente do peito — ideal para aprender o padrão').
exercicio(36, 'Wall sit', quadriceps, [], isolador, iniciante, corpo, [],
          'Costas na parede, joelhos a 90°').
exercicio(37, 'Passada (lunge)', quadriceps, [gluteos], composto, iniciante, halteres, [joelho],
          'Passo à frente, joelho de trás quase toca o solo').
%% Nota de reconciliação: a tabela da Parte IV marca o step-up como
%% contraindicado para o joelho, mas a tabela de substituições da P11 o
%% indica justamente como alternativa segura ("step-up controlado"). Vale a
%% regra mais específica — a amplitude é escolhida pela altura do degrau.
exercicio(38, 'Step-up', quadriceps, [gluteos], composto, iniciante, halteres, [],
          'Subir no banco controlando a descida; degrau baixo se houver dor no joelho').
exercicio(39, 'Smith squat', quadriceps, [gluteos], composto, iniciante, maquina, [],
          'Barra guiada — trajetória previsível para iniciantes').

%% -------------------------------------------------------------------------
%% 4.5 POSTERIORES DE COXA
%% -------------------------------------------------------------------------
exercicio(40, 'Stiff (romeno)', posteriores, [gluteos], composto, intermediario, barra, [lombar],
          'Joelhos levemente flexionados, barra deslizando nas pernas').
exercicio(41, 'Mesa flexora', posteriores, [], isolador, iniciante, maquina, [],
          'De bruços, flexionar até 90°').
exercicio(42, 'Cadeira flexora', posteriores, [], isolador, iniciante, maquina, [joelho],
          'Sentado, flexionar as pernas contra a resistência').
exercicio(43, 'Good morning', posteriores, [gluteos], composto, avancado, barra, [lombar],
          'Barra nas costas, inclinar o tronco à frente').
exercicio(44, 'Nordic curl', posteriores, [], composto, avancado, corpo, [joelho],
          'Controlar a descida apenas com a força dos posteriores').
exercicio(45, 'Single-leg Romanian DL', posteriores, [gluteos, abdomen], composto, intermediario, halteres, [lombar],
          'Unilateral — excelente para equilíbrio e simetria').
exercicio(46, 'Glute-ham raise', posteriores, [gluteos], composto, avancado, maquina, [],
          'Extensão de quadril combinada com flexão de joelho').

%% -------------------------------------------------------------------------
%% 4.6 GLÚTEOS
%% -------------------------------------------------------------------------
exercicio(47, 'Hip thrust', gluteos, [posteriores], composto, iniciante, barra, [],
          'Costas no banco, barra no quadril, empurrar para cima').
exercicio(48, 'Elevação pélvica', gluteos, [posteriores], composto, iniciante, corpo, [],
          'Deitado no chão, elevar o quadril e contrair no topo').
exercicio(49, 'Abdução máquina', gluteos, [], isolador, iniciante, maquina, [quadril],
          'Sentado, abrir as pernas contra a resistência').
exercicio(50, 'Kickback cabo', gluteos, [], isolador, iniciante, cabo, [],
          'Cabo no tornozelo, estender a perna para trás').
exercicio(51, 'Cable pull-through', gluteos, [posteriores], composto, iniciante, cabo, [],
          'Cabo entre as pernas, extensão de quadril').
exercicio(52, 'Sumo deadlift', gluteos, [quadriceps], composto, intermediario, barra, [lombar, quadril],
          'Pés largos, pegada entre as pernas').
exercicio(53, 'B-stance hip thrust', gluteos, [posteriores], composto, intermediario, barra, [],
          'Uma perna dominante, a outra apenas como apoio').

%% -------------------------------------------------------------------------
%% 4.7 BÍCEPS
%% -------------------------------------------------------------------------
exercicio(54, 'Rosca direta barra', biceps, [antebraco], isolador, iniciante, barra, [punho],
          'Cotovelos fixos ao lado do tronco, subida controlada').
exercicio(55, 'Rosca alternada halteres', biceps, [antebraco], isolador, iniciante, halteres, [],
          'Alternar os braços, supinar no topo').
exercicio(56, 'Rosca scott', biceps, [], isolador, intermediario, barra, [cotovelo],
          'Braços apoiados no banco scott').
exercicio(57, 'Rosca martelo', biceps, [antebraco], isolador, iniciante, halteres, [],
          'Pegada neutra, cotovelos fixos').
exercicio(58, 'Rosca concentrada', biceps, [], isolador, iniciante, halteres, [],
          'Sentado, cotovelo apoiado na coxa').
exercicio(59, 'Rosca barra EZ', biceps, [antebraco], isolador, iniciante, barra, [],
          'A barra angulada reduz o estresse no punho').
exercicio(60, 'Spider curl', biceps, [], isolador, intermediario, halteres, [],
          'Banco inclinado, braços pendurados — elimina o momentum').
exercicio(61, 'Cable curl', biceps, [], isolador, iniciante, cabo, [],
          'Cabo baixo — tensão constante').

%% -------------------------------------------------------------------------
%% 4.8 TRÍCEPS
%% -------------------------------------------------------------------------
exercicio(62, 'Tríceps corda', triceps, [], isolador, iniciante, cabo, [],
          'Cabo alto, estender e abrir as cordas embaixo').
exercicio(63, 'Tríceps francês', triceps, [], isolador, intermediario, halteres, [cotovelo],
          'Halter atrás da cabeça, estender para cima').
exercicio(64, 'Tríceps testa', triceps, [], isolador, intermediario, barra, [cotovelo],
          'Deitado, barra EZ desce até a testa').
exercicio(65, 'Mergulho (dip)', triceps, [peito, ombros], composto, intermediario, corpo, [ombro],
          'Barras paralelas, descida controlada').
exercicio(66, 'Extensão unilateral', triceps, [], isolador, iniciante, halteres, [],
          'Um braço por vez, halter atrás da cabeça').
exercicio(67, 'Supino fechado', triceps, [peito], composto, intermediario, barra, [ombro, punho],
          'Pegada na largura dos ombros, cotovelos junto ao corpo').
exercicio(68, 'Overhead cable extension', triceps, [], isolador, iniciante, cabo, [],
          'Cabo baixo, de costas para a máquina, estender acima').
exercicio(69, 'Close-grip push-up', triceps, [peito], composto, iniciante, corpo, [],
          'Mãos próximas, cotovelos rentes ao corpo').

%% -------------------------------------------------------------------------
%% 4.9 ABDÔMEN
%% -------------------------------------------------------------------------
exercicio(70, 'Prancha frontal', abdomen, [], isolador, iniciante, corpo, [],
          'Corpo reto, abdômen contraído, quadril não cai').
exercicio(71, 'Crunch', abdomen, [], isolador, iniciante, corpo, [lombar],
          'Subir apenas as escápulas, sem puxar o pescoço').
exercicio(72, 'Elevação de pernas', abdomen, [], isolador, intermediario, corpo, [lombar],
          'Deitado, elevar as pernas retas até 90°').
exercicio(73, 'Russian twist', abdomen, [], isolador, iniciante, corpo, [lombar],
          'Sentado, girar o tronco com carga').
exercicio(74, 'Dead bug', abdomen, [], isolador, iniciante, corpo, [],
          'Deitado, estender braço e perna opostos').
exercicio(75, 'Bird dog', abdomen, [gluteos], isolador, iniciante, corpo, [],
          'Quatro apoios, estender braço e perna opostos').
exercicio(76, 'Prancha lateral', abdomen, [], isolador, iniciante, corpo, [],
          'Apoio lateral, corpo alinhado').
exercicio(77, 'Cable woodchop', abdomen, [], composto, intermediario, cabo, [],
          'Diagonal alto-baixo (ou inversa) com rotação controlada').
exercicio(78, 'Pallof press', abdomen, [], isolador, iniciante, cabo, [],
          'Antirrotação: segurar o cabo e estender os braços à frente').
exercicio(79, 'Ab wheel', abdomen, [], composto, intermediario, corpo, [lombar],
          'Rolar para a frente mantendo o core contraído').
exercicio(80, 'Hanging knee raise', abdomen, [], composto, intermediario, corpo, [],
          'Pendurado na barra, subir os joelhos até o peito').

%% -------------------------------------------------------------------------
%% 4.10 PANTURRILHA
%% -------------------------------------------------------------------------
exercicio(81, 'Panturrilha em pé', panturrilha, [], isolador, iniciante, maquina, [],
          'Pernas estendidas, subir na ponta dos pés').
exercicio(82, 'Panturrilha sentado', panturrilha, [], isolador, iniciante, maquina, [],
          'Joelhos a 90° — ênfase no sóleo').
exercicio(83, 'Panturrilha no leg press', panturrilha, [], isolador, iniciante, maquina, [],
          'Ponta dos pés na plataforma, empurrar').
exercicio(84, 'Donkey calf raise', panturrilha, [], isolador, intermediario, maquina, [],
          'Tronco inclinado — maior alongamento').

%% -------------------------------------------------------------------------
%% 4.11 ANTEBRAÇO
%% -------------------------------------------------------------------------
exercicio(85, 'Rosca de punho', antebraco, [], isolador, iniciante, barra, [punho],
          'Antebraços apoiados, flexionar apenas os punhos').
exercicio(86, 'Rosca de punho reversa', antebraco, [], isolador, iniciante, barra, [punho],
          'Pegada pronada — trabalha os extensores').

%% -------------------------------------------------------------------------
%% 4.12 VARIAÇÕES CONTEXTUAIS (87-92)
%% O documento define "86 exercícios fundamentais + 6 variações contextuais".
%% Estas seis existem para cobrir o cenário de peso corporal / casa básico,
%% em que a tabela principal deixa membros inferiores praticamente sem opção.
%% -------------------------------------------------------------------------
exercicio(87, 'Agachamento livre sem carga', quadriceps, [gluteos, abdomen], composto, iniciante, corpo, [],
          'Pés na largura dos ombros, descer até a paralela controlando o tronco').
exercicio(88, 'Afundo corporal', quadriceps, [gluteos], composto, iniciante, corpo, [joelho],
          'Passo à frente sem carga, joelho de trás quase tocando o solo').
exercicio(89, 'Panturrilha no step', panturrilha, [], isolador, iniciante, corpo, [],
          'Ponta dos pés no degrau, descer o calcanhar e subir ao máximo').
exercicio(90, 'Hip hinge com elástico', posteriores, [gluteos], composto, iniciante, corpo, [lombar],
          'Elástico sob os pés, quadril para trás com a lombar neutra').
exercicio(91, 'Hollow body hold', abdomen, [], isolador, intermediario, corpo, [lombar],
          'Lombar colada no solo, braços e pernas estendidos acima da linha').
exercicio(92, 'Remada invertida', costas, [biceps], composto, iniciante, corpo, [],
          'Barra baixa ou mesa firme, corpo reto, puxar o peito até a barra').

%% -------------------------------------------------------------------------
%% total_exercicios(-N) — cardinalidade da base (usado nos testes)
%% -------------------------------------------------------------------------
total_exercicios(N) :-
    aggregate_all(count, exercicio(_,_,_,_,_,_,_,_,_), N).
