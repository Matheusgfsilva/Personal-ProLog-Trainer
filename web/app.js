/* =========================================================================
   Sistema Especialista de Treinamento Físico — interface

   Este arquivo NÃO contém nenhuma regra de treino. Ele monta o formulário a
   partir dos metadados que o Prolog expõe em /api/metadados, envia as
   respostas para /api/programa e desenha o que voltar. Toda a inferência
   acontece no servidor Prolog.
   ========================================================================= */

'use strict';

/* ------------------------------------------------------------------ tema */

const TEMA_CHAVE = 'set-tema';

function aplicarTema(tema) {
  document.documentElement.dataset.tema = tema;
  const rotulo = document.querySelector('.tema-rotulo');
  if (rotulo) rotulo.textContent = tema === 'escuro' ? 'Claro' : 'Escuro';
}

function iniciarTema() {
  const salvo = localStorage.getItem(TEMA_CHAVE);
  const preferido = window.matchMedia('(prefers-color-scheme: dark)').matches
    ? 'escuro' : 'claro';
  aplicarTema(salvo || preferido);

  document.getElementById('alternarTema').addEventListener('click', () => {
    const novo = document.documentElement.dataset.tema === 'escuro' ? 'claro' : 'escuro';
    aplicarTema(novo);
    localStorage.setItem(TEMA_CHAVE, novo);
  });

  // Segue o sistema enquanto o usuário não escolher manualmente.
  window.matchMedia('(prefers-color-scheme: dark)').addEventListener('change', (e) => {
    if (!localStorage.getItem(TEMA_CHAVE)) aplicarTema(e.matches ? 'escuro' : 'claro');
  });
}

/* --------------------------------------------------------------- helpers */

function el(tag, atributos = {}, filhos = []) {
  const node = document.createElement(tag);
  for (const [chave, valor] of Object.entries(atributos)) {
    if (valor === null || valor === undefined || valor === false) continue;
    if (chave === 'class') node.className = valor;
    else if (chave === 'texto') node.textContent = valor;
    else if (chave === 'html') node.innerHTML = valor;
    else if (chave.startsWith('on')) node.addEventListener(chave.slice(2), valor);
    else node.setAttribute(chave, valor === true ? '' : valor);
  }
  for (const filho of [].concat(filhos)) {
    if (filho === null || filho === undefined) continue;
    node.append(filho instanceof Node ? filho : document.createTextNode(filho));
  }
  return node;
}

/** Converte `casa_com_halteres` em `Casa com halteres` para exibição. */
function legivel(valor) {
  if (typeof valor === 'number') return String(valor);
  const texto = String(valor).replace(/_/g, ' ');
  return texto.charAt(0).toUpperCase() + texto.slice(1);
}

function mostrarTela(id) {
  for (const tela of document.querySelectorAll('.tela')) tela.hidden = tela.id !== id;
  window.scrollTo({ top: 0, behavior: 'smooth' });
}

/* ------------------------------------------------------ montagem do form */

let METADADOS = null;

/* Campos que ocupam a linha inteira por terem muitas opções. */
const CAMPOS_LARGOS = new Set(['nome', 'lesao', 'condicao', 'foco', 'equipamento', 'tempo_treino']);

async function carregarMetadados() {
  const resposta = await fetch('/api/metadados');
  if (!resposta.ok) throw new Error('Falha ao carregar os metadados do sistema');
  METADADOS = await resposta.json();

  const container = document.getElementById('camposFormulario');
  container.replaceChildren(...METADADOS.campos.map(construirCampo));

  const lista = document.getElementById('listaPerfis');
  lista.replaceChildren(...METADADOS.perfis.map((nome) =>
    el('button', {
      type: 'button',
      class: 'perfil-atalho',
      texto: legivel(nome),
      onclick: () => carregarExemplo(nome),
    })
  ));
}

function construirCampo(campo) {
  const explicacao = campo.explicacao
    ? el('div', { class: 'campo__explicacao', hidden: true, texto: campo.explicacao })
    : null;

  const cabecalho = el('div', { class: 'campo__cabecalho' }, [
    el('label', { class: 'campo__rotulo', for: `campo-${campo.nome}` , texto: campo.rotulo }),
    explicacao
      ? el('button', {
          type: 'button',
          class: 'campo__porque',
          texto: 'por quê?',
          onclick: () => { explicacao.hidden = !explicacao.hidden; },
        })
      : null,
  ]);

  return el('div', {
    class: 'campo' + (CAMPOS_LARGOS.has(campo.nome) ? ' campo--largo' : ''),
    'data-campo': campo.nome,
  }, [cabecalho, explicacao, construirControle(campo)]);
}

function construirControle(campo) {
  switch (campo.tipo) {
    case 'texto':
      return el('input', {
        type: 'text', id: `campo-${campo.nome}`, name: campo.nome,
        placeholder: 'Seu nome', autocomplete: 'given-name',
      });

    case 'inteiro':
    case 'numero':
      return el('input', {
        type: 'number', id: `campo-${campo.nome}`, name: campo.nome,
        min: campo.min, max: campo.max,
        step: campo.tipo === 'inteiro' ? '1' : 'any',
        placeholder: `${campo.min} a ${campo.max}`,
      });

    case 'numero_ou': {
      const entrada = el('input', {
        type: 'number', id: `campo-${campo.nome}`, name: campo.nome,
        min: campo.min, max: campo.max, step: 'any',
        placeholder: `${campo.min} a ${campo.max}`,
      });
      const caixa = el('input', {
        type: 'checkbox', id: `campo-${campo.nome}-alt`,
        onchange: (e) => { entrada.disabled = e.target.checked; if (e.target.checked) entrada.value = ''; },
      });
      return el('div', {}, [
        entrada,
        el('label', { class: 'linha-opcional', for: `campo-${campo.nome}-alt` },
           [caixa, legivel(campo.alternativa)]),
      ]);
    }

    case 'opcao':
      return el('div', { class: 'opcoes', role: 'radiogroup' },
        campo.opcoes.map((opcao) =>
          el('label', { class: 'opcao' }, [
            el('input', { type: 'radio', name: campo.nome, value: opcao }),
            el('span', { texto: legivel(opcao) }),
          ])
        ));

    case 'multi':
      return el('div', { class: 'opcoes' },
        campo.opcoes.map((opcao) =>
          el('label', { class: 'opcao' }, [
            el('input', {
              type: 'checkbox', name: campo.nome, value: opcao,
              onchange: (e) => sincronizarMultiplaEscolha(e.target, campo),
            }),
            el('span', { texto: legivel(opcao) }),
          ])
        ));

    default:
      return el('input', { type: 'text', name: campo.nome });
  }
}

/**
 * Em listas de múltipla escolha, "nenhuma" é exclusiva: marcar qualquer
 * outra opção a desmarca, e vice-versa.
 */
function sincronizarMultiplaEscolha(alvo, campo) {
  const neutra = campo.opcoes[0];
  const todas = [...document.querySelectorAll(`input[name="${campo.nome}"]`)];
  if (alvo.value === neutra && alvo.checked) {
    todas.filter((i) => i.value !== neutra).forEach((i) => { i.checked = false; });
  } else if (alvo.checked) {
    todas.filter((i) => i.value === neutra).forEach((i) => { i.checked = false; });
  }
}

/* ------------------------------------------------------ leitura do form */

function lerRespostas() {
  const respostas = {};
  for (const campo of METADADOS.campos) {
    const valor = lerCampo(campo);
    if (valor !== null) respostas[campo.nome] = valor;
  }
  return respostas;
}

function lerCampo(campo) {
  if (campo.tipo === 'multi') {
    const marcados = [...document.querySelectorAll(`input[name="${campo.nome}"]:checked`)]
      .map((i) => i.value);
    return marcados.length ? marcados : null;
  }

  if (campo.tipo === 'opcao') {
    const escolhido = document.querySelector(`input[name="${campo.nome}"]:checked`);
    return escolhido ? escolhido.value : null;
  }

  if (campo.tipo === 'numero_ou') {
    const alternativa = document.getElementById(`campo-${campo.nome}-alt`);
    if (alternativa && alternativa.checked) return campo.alternativa;
  }

  const entrada = document.getElementById(`campo-${campo.nome}`);
  const texto = entrada ? entrada.value.trim() : '';
  return texto === '' ? null : texto;
}

function preencherFormulario(respostas) {
  for (const campo of METADADOS.campos) {
    const valor = respostas[campo.nome];
    if (valor === undefined) continue;

    if (campo.tipo === 'multi') {
      const lista = [].concat(valor).map(String);
      for (const item of document.querySelectorAll(`input[name="${campo.nome}"]`)) {
        item.checked = lista.includes(item.value);
      }
    } else if (campo.tipo === 'opcao') {
      for (const item of document.querySelectorAll(`input[name="${campo.nome}"]`)) {
        item.checked = item.value === String(valor);
      }
    } else if (campo.tipo === 'numero_ou') {
      const alternativa = document.getElementById(`campo-${campo.nome}-alt`);
      const entrada = document.getElementById(`campo-${campo.nome}`);
      const ehAlternativa = String(valor) === String(campo.alternativa);
      alternativa.checked = ehAlternativa;
      entrada.disabled = ehAlternativa;
      entrada.value = ehAlternativa ? '' : valor;
    } else {
      const entrada = document.getElementById(`campo-${campo.nome}`);
      if (entrada) entrada.value = valor;
    }
  }
}

async function carregarExemplo(nome) {
  const resposta = await fetch(`/api/exemplo?nome=${encodeURIComponent(nome)}`);
  if (!resposta.ok) return;
  preencherFormulario(await resposta.json());
  document.getElementById('erroFormulario').hidden = true;
}

/* ------------------------------------------------------------- submissão */

let ULTIMO_PROGRAMA = null;

async function gerarPrograma(evento) {
  evento.preventDefault();

  const caixaErro = document.getElementById('erroFormulario');
  caixaErro.hidden = true;

  const respostas = lerRespostas();
  const faltantes = METADADOS.campos
    .filter((c) => respostas[c.nome] === undefined)
    .map((c) => c.rotulo);

  if (faltantes.length) {
    mostrarErros('Faltam respostas para continuar:', faltantes);
    return;
  }

  mostrarTela('telaCarregando');

  try {
    const resposta = await fetch('/api/programa', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ respostas }),
    });

    const dados = await resposta.json();

    if (!resposta.ok) {
      mostrarTela('telaFormulario');
      mostrarErros(dados.erro || 'Não foi possível gerar o programa.', dados.detalhes || []);
      return;
    }

    ULTIMO_PROGRAMA = dados;
    desenharPrograma(dados);
    mostrarTela('telaResultado');
  } catch (erro) {
    mostrarTela('telaFormulario');
    mostrarErros('Falha de comunicação com o servidor Prolog.', [String(erro)]);
  }
}

function mostrarErros(titulo, itens) {
  const caixa = document.getElementById('erroFormulario');
  caixa.replaceChildren(
    el('strong', { texto: titulo }),
    itens.length ? el('ul', {}, itens.map((t) => el('li', { texto: t }))) : null
  );
  caixa.hidden = false;
  caixa.scrollIntoView({ behavior: 'smooth', block: 'center' });
}

/* --------------------------------------------------- desenho do programa */

function desenharPrograma(p) {
  const raiz = document.getElementById('resultado');
  raiz.replaceChildren(
    faixaTitulo(p),
    cartoesMetricas(p),
    secaoRestricoes(p.restricoes),
    secaoEstrategia(p.estrategia),
    secaoSubstituicoes(p.substituicoes),
    secaoSessoes(p.sessoes),
    secaoVolume(p.volumeAlvo, p.verificacao),
    secaoPeriodizacao(p.periodizacao),
    secaoCardio(p.cardio),
    secaoTecnicas(p.tecnicas),
    secaoNutricao(p.nutricao),
    secaoCooldown(p.cooldown),
    secaoRedFlags(p.redFlags, p.disclaimer)
  );
}

function faixaTitulo(p) {
  return el('div', { class: 'faixa-titulo' }, [
    el('h2', { texto: `Programa de ${p.nome}` }),
    el('p', { texto: `${p.estrategia.split} · ${p.estrategia.dias} dias por semana · ` +
                     `${p.estrategia.tempoSessao} min por sessão · objetivo: ${legivel(p.estrategia.objetivo)}` }),
  ]);
}

function metrica(rotulo, valor, nota) {
  return el('div', { class: 'cartao-metrica' }, [
    el('div', { class: 'cartao-metrica__rotulo', texto: rotulo }),
    el('div', { class: 'cartao-metrica__valor', texto: valor }),
    nota ? el('div', { class: 'cartao-metrica__nota', texto: nota }) : null,
  ]);
}

function cartoesMetricas(p) {
  const perfil = p.perfil;
  return el('div', { class: 'cartoes' }, [
    metrica('Nível', legivel(perfil.nivel), `${perfil.idade} anos · ${legivel(perfil.sexo)}`),
    metrica('IMC', perfil.imc, legivel(perfil.classeImc)),
    metrica('Composição', perfil.composicao.split('—')[0].trim(), perfil.composicao.split('—')[1]?.trim()),
    metrica('Recuperação', legivel(perfil.recuperacao), `${perfil.intervalo} por músculo`),
    metrica('Risco articular', legivel(perfil.riscoArticular), `${perfil.peso} kg · ${perfil.altura} cm`),
    metrica('Exercícios/sessão', `até ${perfil.maxExercicios}`, 'limite de tempo e descanso'),
    metrica('Base de exercícios', `${perfil.baseDisponivel} de ${perfil.baseTotal}`, 'após todos os filtros'),
  ]);
}

function secao(titulo, filhos) {
  return el('section', { class: 'secao' }, [el('h3', { texto: titulo }), ...[].concat(filhos)]);
}

function secaoRestricoes(r) {
  const semRestricoes = r.lesoes.length === 0 && r.condicoes.length === 0;

  if (semRestricoes) {
    return secao('Restrições ativas', [
      el('p', { class: 'vazio',
                texto: 'Nenhuma lesão ou condição médica declarada — acervo de exercícios sem restrições clínicas.' }),
    ]);
  }

  const conteudo = [
    el('dl', { class: 'par' }, [
      el('dt', { texto: 'Lesões declaradas' }),
      el('dd', { texto: r.lesoes.length ? r.lesoes.map(legivel).join(', ') : 'nenhuma' }),
      el('dt', { texto: 'Condições médicas' }),
      el('dd', { texto: r.condicoes.length ? r.condicoes.map(legivel).join(', ') : 'nenhuma' }),
    ]),
  ];

  for (const protocolo of r.protocolos) {
    conteudo.push(el('div', { class: 'protocolo' }, [
      el('div', { class: 'protocolo__titulo', texto: `Protocolo — ${legivel(protocolo.condicao)}` }),
      el('ul', { class: 'lista-limpa' }, [
        ...protocolo.alertas.map((t) => el('li', { class: 'alerta-item', texto: t })),
        ...protocolo.recomendacoes.map((t) => el('li', { class: 'rec-item', texto: t })),
      ]),
    ]));
  }

  return secao('Restrições ativas', conteudo);
}

function secaoEstrategia(e) {
  return secao('Estratégia deduzida', [
    el('dl', { class: 'par' }, [
      el('dt', { texto: 'Split selecionado' }),      el('dd', { texto: e.split }),
      el('dt', { texto: 'Objetivo' }),               el('dd', { texto: legivel(e.objetivo) }),
      el('dt', { texto: 'Foco muscular' }),          el('dd', { texto: legivel(e.foco) }),
      el('dt', { texto: 'Repetições' }),             el('dd', { texto: e.reps }),
      el('dt', { texto: 'Séries por exercício' }),   el('dd', { texto: `${e.seriesMin} a ${e.seriesMax}` }),
      el('dt', { texto: 'Intensidade' }),            el('dd', { texto: `RPE ${e.rpe} (${e.rir} RIR) · ${e.percentual1rm} de 1RM` }),
      el('dt', { texto: 'Tempo de execução' }),      el('dd', { texto: `${e.tempoExecucao} (excêntrico-pausa-concêntrico)` }),
      el('dt', { texto: 'Proporção alvo' }),         el('dd', { texto: `${e.proporcaoComposto}% compostos / ${100 - e.proporcaoComposto}% isoladores` }),
    ]),
  ]);
}

function secaoSubstituicoes(trocas) {
  if (!trocas.length) return null;
  return secao('Substituições sugeridas (por lesão)',
    trocas.map((t) => el('div', { class: 'troca' }, [
      el('div', { class: 'troca__de', texto: `${t.proibido} (${legivel(t.lesao)})` }),
      el('div', { class: 'troca__para', texto: `→ ${t.substituto}` }),
      el('div', { class: 'troca__motivo', texto: t.motivo }),
    ])));
}

function secaoSessoes(sessoes) {
  return secao('Programa semanal', sessoes.map(desenharSessao));
}

function desenharSessao(s) {
  const cabecalho = el('div', { class: 'sessao__cabecalho' }, [
    el('div', { class: 'sessao__numero', texto: String(s.ordem) }),
    el('div', { class: 'sessao__titulo', texto: s.nome }),
  ]);

  if (s.tipo === 'cardio') {
    return el('div', { class: 'sessao' }, [
      cabecalho,
      el('div', { class: 'aquecimento' }, [
        el('div', { class: 'aquecimento__titulo', texto: 'Recuperação ativa' }),
        el('div', { texto: s.recomendacao }),
      ]),
    ]);
  }

  const aquecimento = el('div', { class: 'aquecimento' }, [
    el('div', { class: 'aquecimento__titulo',
                texto: `Aquecimento RAMP (${s.aquecimento.segmento}) — ${s.aquecimento.total} minutos` }),
    ...s.aquecimento.fases.map((f) => el('div', { class: 'aquecimento__fase' }, [
      el('b', { texto: f.fase }),
      el('span', { class: 'aquecimento__min', texto: `${f.minutos} min` }),
      el('span', { texto: f.descricao }),
    ])),
  ]);

  const tabela = el('table', {}, [
    el('thead', {}, el('tr', {}, [
      el('th', { texto: '#' }),
      el('th', { texto: 'Exercício' }),
      el('th', { texto: 'Séries × reps' }),
      el('th', { texto: 'RPE' }),
      el('th', { texto: 'Descanso' }),
      el('th', { texto: 'Tempo' }),
    ])),
    el('tbody', {}, s.exercicios.map((ex, i) => el('tr', {}, [
      el('td', { class: 'num', texto: String(i + 1) }),
      el('td', {}, [
        el('div', { class: 'exercicio-nome', texto: ex.nome }),
        el('div', {}, [
          el('span', {
            class: 'etiqueta' + (ex.tipo === 'composto' ? ' etiqueta--composto' : ''),
            texto: ex.tipo,
          }),
          el('span', { class: 'etiqueta', texto: legivel(ex.grupo) }),
          el('span', { class: 'etiqueta', texto: legivel(ex.equipamento) }),
        ]),
        el('div', { class: 'exercicio-dica', texto: ex.dica }),
      ]),
      el('td', { class: 'num', texto: `${ex.series} × ${ex.reps}` }),
      el('td', { class: 'num', texto: ex.rpe }),
      el('td', { class: 'num', texto: ex.descanso }),
      el('td', { class: 'num', texto: ex.tempo }),
    ]))),
  ]);

  return el('div', { class: 'sessao' }, [
    cabecalho, aquecimento, el('div', { class: 'tabela-envolucro' }, tabela),
  ]);
}

function secaoVolume(alvo, verificacao) {
  const porGrupo = new Map(verificacao.map((v) => [v.grupo, v]));
  const maximo = Math.max(20, ...alvo.map((a) => a.series),
                              ...verificacao.map((v) => v.prescrito));

  const linhas = alvo.map((a) => {
    const v = porGrupo.get(a.grupo);
    const prescrito = v ? v.prescrito : 0;
    const situacao = v ? v.situacao : 'abaixo';
    return el('div', { class: 'barra-volume' }, [
      el('div', { texto: legivel(a.grupo) }),
      el('div', { class: 'barra-volume__trilho', title: `alvo ${a.series} · prescrito ${prescrito}` },
        el('div', {
          class: `barra-volume__preenchimento barra-volume__preenchimento--${situacao}`,
          style: `width: ${Math.round((prescrito / maximo) * 100)}%`,
        })),
      el('div', { class: 'barra-volume__valor', texto: `${prescrito} / ${a.series}` }),
    ]);
  });

  return secao('Volume semanal — prescrito / alvo (séries)', [
    ...linhas,
    el('div', { class: 'caixa-aviso',
      texto: 'O alvo já embute idade, composição corporal e foco muscular. ' +
             'Ficar abaixo é esperado quando o tempo por sessão ou os equipamentos ' +
             'disponíveis limitam o número de exercícios.' }),
  ]);
}

function secaoPeriodizacao(p) {
  return secao('Periodização e progressão', [
    el('dl', { class: 'par' }, [
      el('dt', { texto: 'Deload' }),   el('dd', { texto: p.deload }),
      el('dt', { texto: 'Estratégia' }), el('dd', { texto: p.estrategia }),
    ]),
    el('h4', { texto: 'Mesociclo de 4 semanas' }),
    el('div', { class: 'tabela-envolucro' }, el('table', {}, [
      el('thead', {}, el('tr', {}, [
        el('th', { texto: 'Semana' }), el('th', { texto: 'RPE alvo' }),
        el('th', { texto: 'Volume' }), el('th', { texto: 'Estratégia' }),
      ])),
      el('tbody', {}, p.mesociclo.map((s) => el('tr', {}, [
        el('td', { class: 'num', texto: String(s.semana) }),
        el('td', { texto: s.rpe }),
        el('td', { class: 'num', texto: `${s.volume}%` }),
        el('td', { texto: s.descricao }),
      ]))),
    ])),
    el('h4', { texto: 'Regras de ajuste' }),
    el('ul', { class: 'lista-limpa' }, [
      el('li', { texto: `Progressão: ${p.regraProgressao}` }),
      el('li', { texto: `Estagnação: ${p.regraEstagnacao}` }),
    ]),
  ]);
}

function secaoCardio(c) {
  return secao('Cardio integrado', [
    el('dl', { class: 'par' }, [
      el('dt', { texto: 'Tipo' }),       el('dd', { texto: c.tipo }),
      el('dt', { texto: 'Frequência' }), el('dd', { texto: c.frequencia }),
      el('dt', { texto: 'Duração' }),    el('dd', { texto: c.duracao }),
      el('dt', { texto: 'Quando' }),     el('dd', { texto: c.quando }),
    ]),
    el('div', { class: 'caixa-aviso',
      texto: 'HIIT não deve ser feito no mesmo dia do treino de pernas — interfere na recuperação.' }),
  ]);
}

function secaoTecnicas(tecnicas) {
  if (!tecnicas.length) return null;
  return secao('Técnicas avançadas de intensidade', [
    el('p', { class: 'vazio', texto: 'Usar com parcimônia: 1 a 2 exercícios por treino.' }),
    el('div', { class: 'tabela-envolucro' }, el('table', {}, [
      el('thead', {}, el('tr', {}, [
        el('th', { texto: 'Técnica' }), el('th', { texto: 'Como funciona' }),
        el('th', { texto: 'Quando usar' }), el('th', { texto: 'Exemplo' }),
      ])),
      el('tbody', {}, tecnicas.map((t) => el('tr', {}, [
        el('td', {}, el('strong', { texto: t.nome })),
        el('td', { texto: t.como }),
        el('td', { texto: t.quando }),
        el('td', { texto: t.exemplo }),
      ]))),
    ])),
  ]);
}

function secaoNutricao(n) {
  return secao('Nutrição, sono e hidratação', [
    el('dl', { class: 'par' }, [el('dt', { texto: 'Calorias' }), el('dd', { texto: n.calorias })]),
    el('h4', { texto: 'Macronutrientes por dia' }),
    el('div', { class: 'tabela-envolucro' }, el('table', {}, [
      el('thead', {}, el('tr', {}, [
        el('th', { texto: 'Macro' }), el('th', { texto: 'Quantidade' }), el('th', { texto: 'Observação' }),
      ])),
      el('tbody', {}, n.macros.map((m) => el('tr', {}, [
        el('td', { texto: legivel(m.macro) }),
        el('td', { class: 'num', texto: `${m.min} a ${m.max} g` }),
        el('td', { texto: m.observacao }),
      ]))),
    ])),
    el('h4', { texto: 'Timing' }),
    el('ul', { class: 'lista-limpa' },
      n.timing.map((t) => el('li', { texto: `${t.momento}: ${t.recomendacao}` }))),
    el('h4', { texto: 'Sono' }),
    el('ul', { class: 'lista-limpa' },
      n.sono.map((s) => el('li', { texto: `${s.aspecto}: ${s.recomendacao}` }))),
    el('h4', { texto: 'Hidratação' }),
    el('ul', { class: 'lista-limpa' }, [
      el('li', { texto: `Ao longo do dia: ${n.hidratacaoDiaria.min} a ${n.hidratacaoDiaria.max} ml` }),
      ...n.hidratacao.map((h) => el('li', { texto: `${h.momento}: ${h.recomendacao}` })),
    ]),
  ]);
}

function secaoCooldown(c) {
  return secao('Volta à calma', [
    el('ul', { class: 'lista-limpa' },
      c.etapas.map((e) => el('li', { texto: `${e.nome} (${e.duracao}): ${e.descricao}` }))),
    el('h4', { texto: 'Alongamentos por grupo' }),
    el('ul', { class: 'lista-limpa' },
      c.alongamentos.map((a) => el('li', { texto: `${legivel(a.grupo)}: ${a.descricao}` }))),
  ]);
}

function secaoRedFlags(flags, disclaimer) {
  return secao('Red flags — quando parar o treino', [
    el('div', { class: 'tabela-envolucro' }, el('table', {}, [
      el('thead', {}, el('tr', {}, [el('th', { texto: 'Sinal' }), el('th', { texto: 'Ação' })])),
      el('tbody', {}, flags.map((f) => el('tr', {}, [
        el('td', { texto: f.sinal }), el('td', { texto: f.acao }),
      ]))),
    ])),
    el('div', { class: 'caixa-aviso' }, disclaimer.map((l) => el('div', { texto: l }))),
  ]);
}

/* -------------------------------------------------------------- exportar */

function baixarJson() {
  if (!ULTIMO_PROGRAMA) return;
  const blob = new Blob([JSON.stringify(ULTIMO_PROGRAMA, null, 2)], { type: 'application/json' });
  const url = URL.createObjectURL(blob);
  const link = el('a', { href: url, download: `programa-${ULTIMO_PROGRAMA.nome}.json` });
  document.body.append(link);
  link.click();
  link.remove();
  URL.revokeObjectURL(url);
}

/* ------------------------------------------------------------- inicialização */

async function iniciar() {
  iniciarTema();

  document.getElementById('formulario').addEventListener('submit', gerarPrograma);
  document.getElementById('botaoLimpar').addEventListener('click', () => {
    document.getElementById('formulario').reset();
    for (const entrada of document.querySelectorAll('input[type="number"]')) entrada.disabled = false;
    document.getElementById('erroFormulario').hidden = true;
  });
  document.getElementById('botaoVoltar').addEventListener('click', () => mostrarTela('telaFormulario'));
  document.getElementById('botaoImprimir').addEventListener('click', () => window.print());
  document.getElementById('botaoBaixar').addEventListener('click', baixarJson);

  try {
    await carregarMetadados();
  } catch (erro) {
    document.getElementById('camposFormulario').replaceChildren(
      el('div', { class: 'alerta alerta--erro',
                  texto: 'Não foi possível falar com o servidor Prolog. Ele ainda está no ar?' })
    );
  }
}

document.addEventListener('DOMContentLoaded', iniciar);
