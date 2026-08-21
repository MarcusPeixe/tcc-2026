#import "activities-plan/lib.typ" as psg

#show: psg.plan.with(
  logo: image("assets/each-logo.svg", width: 130pt),
  institution: [
    *UNIVERSIDADE DE SÃO PAULO*

    ESCOLA DE ARTES, CIÊNCIAS E HUMANIDADES

    GRADUAÇÃO EM SISTEMAS DE INFORMAÇÃO
  ],
  author: (given: "Marcus Vinícius Araújo", surname: "Peixoto"),
  document-type: "Plano de Atividades de PSG",
  title: "Análise Estática de Testes de Software Quântico: Um Estudo de Caso no Framework Qiskit Machine Learning",
  location: "São Paulo",
  date: "2026",

  preamble: [
    Plano de atividades apresentado como parte dos requisitos necessários para cumprimento da disciplina ACH2018 -- Projeto Supervisionado ou de Graduação II.
  ],
  advisor: [*Orientador:* Prof. Dr. Marcos Lordello Chaim],

  abstract: [
    A computação quântica introduz novos paradigmas computacionais, como sobreposição, entrelaçamento e processos inerentemente estocásticos. Isso exige novas abordagens para a engenharia e testes de software. Atualmente, muitos sistemas quânticos são implementados por meio de frameworks que simulam o hardware de um computador quântico, tais como Qiskit, PennyLane e Cirq. O aprendizado de máquina é uma das aplicações mais promissoras nesta área, e desta forma, este projeto foca no teste de software quântico dentro do ecossistema IBM, especificamente no framework Qiskit Machine Learning. O objetivo principal deste trabalho é analisar como o framework testa o código desenvolvido, e as técnicas empregadas por estes testes para avaliar os fenômenos quânticos com precisão. A metodologia baseia-se no desenvolvimento de um analisador estático de códigos Python, utilizando o módulo nativo `ast` (Abstract Syntax Tree), para reconhecer e extrair automaticamente trechos de código de testes do repositório. Uma vez identificados, esses testes serão analisados de forma a categorizar as técnicas de validação utilizadas. Como resultados esperados, o trabalho fornecerá uma análise crítica da adequação dessas técnicas e proporá um conjunto de diretrizes formais para orientar desenvolvedores na criação de testes eficazes para programas quânticos.
  ],
  // group-project-specifities: [],
  keywords: ("Computação Quântica", "Teste de Software", "Qiskit Machine Learning", "Análise Estática", "AST"),
  modality: [
    - [x] Trabalho de Graduação Curto -- 1 semestre -- individual
    - [ ] Trabalho de Graduação Longo (parte 1) -- 1 ano -- individual
    - [ ] Trabalho de Graduação Longo (parte 2) -- 1 ano -- individual
    - [ ] Trabalho de Graduação Curto -- 1 semestre -- grupo
    - [ ] Trabalho de Graduação Longo (parte 1) -- 1 ano -- grupo
    - [ ] Trabalho de Graduação Longo (parte 2) -- 1 ano -- grupo
  ],

  bibliography: read("referencias.bib"),
)

= Apresentação do problema

A computação clássica tem sido o pilar do desenvolvimento tecnológico moderno. Contudo, a computação quântica consolida-se como um paradigma revolucionário, com potencial para solucionar problemas considerados intratáveis classicamente #psg.cite("murillo2024"). As características operacionais da computação quântica diferem radicalmente das clássicas, fundamentando-se em fenômenos da mecânica quântica, tais como a sobreposição de estados, o entrelaçamento entre _qubits_ e a natureza intrinsecamente estocástica de seus processos de medição.

Atualmente, o desenvolvimento de sistemas quânticos ocorre por meio da utilização de _frameworks_ especializados, como o Qiskit (IBM), PennyLane, Cirq (Google) e Classiq. No entanto, as práticas de Engenharia de Software voltadas para essas arquiteturas ainda estão em estágio inicial. A atividade de teste de software é particularmente desafiadora nesse contexto: não é possível inspecionar o estado interno de um sistema quântico de forma determinística sem causar o colapso de sua sobreposição, e os resultados das execuções são probabilísticos por natureza.

Considerando que uma das aplicações mais promissoras dessa tecnologia reside no aprendizado de máquina e na inteligência artificial, este trabalho concentra-se no _framework_ Qiskit Machine Learning #psg.cite("qiskit_ml"). Existe atualmente uma lacuna na literatura e nas diretrizes de desenvolvimento a respeito de como validar sistemas híbridos (_classical-quantum_). O problema de pesquisa concentra-se em investigar como os próprios criadores dessas ferramentas testam seus códigos. É imprescindível analisar as práticas internas desses repositórios para compreender como propriedades como sobreposição, entrelaçamento e processos estocásticos são validados estruturalmente.

= Objetivos

O objetivo geral deste trabalho é analisar como o framework Qiskit Machine Learning testa o código desenvolvido, visando verificar as técnicas de teste de software utilizadas. Em particular, a análise foca em determinar se (e como) estes testes avaliam aspectos puramente quânticos, como a sobreposição, o entrelaçamento e os processos estocásticos.

Para alcançar o objetivo geral, são definidos os seguintes objetivos específicos:
- Desenvolver um analisador estático (similar ao _front-end_ de um compilador, mais especificamente à fase de análise semântica) de código em linguagem Python, empregando o módulo `ast` #psg.cite("python_ast"), para mapear e rastrear sistematicamente os testes de software;
- Identificar e extrair automaticamente trechos de código de testes presentes no framework _Qiskit Machine Learning_;
- Analisar qualitativamente o código de teste extraído para a identificação das técnicas utilizadas e de quais aspectos da computação quântica são cobertos por elas;
- Elaborar um relatório consolidado que detalhe os testes analisados, categorizando as abordagens utilizadas pelos desenvolvedores do ecossistema IBM.

= Materiais e métodos

O projeto enquadra-se metodologicamente como uma pesquisa de caráter exploratório e aplicado, utilizando técnicas de engenharia de software e análise estática de código. Os recursos tecnológicos utilizados serão a linguagem de programação Python e sua biblioteca nativa `ast` (Abstract Syntax Tree), além do acesso ao repositório público do Qiskit Machine Learning no GitHub.

A metodologia será dividida em quatro fases operacionais:
1. *Desenvolvimento do Analisador Estático:* Será construída uma ferramenta em Python capaz de percorrer a árvore de sintaxe abstrata do código-fonte do Qiskit. O script identificará assinaturas de funções (ex.: `def test_...`) e classes derivadas de ferramentas de validação clássicas (como `unittest` ou `pytest`).
2. *Identificação e Extração:* O script será executado no código-fonte do Qiskit Machine Learning para realizar o _scraping_ e o isolamento dos trechos de código voltados exclusivamente ao teste de implementação da ferramenta.
3. *Análise Qualitativa e Inspeção de Código:* Os trechos de testes extraídos serão submetidos a uma análise para identificar os padrões adotados. Será verificado como os desenvolvedores lidam com testes estocásticos (ex.: uso de tolerâncias estatísticas) e se invocam simuladores livres de ruído para verificar distribuições de probabilidade que comprovem entrelaçamento e sobreposição.
4. *Confecção do Relatório:* Por fim, os dados e observações coletados serão agrupados de modo a compor um relatório analítico estruturado sobre o ecossistema de testes do _framework_.

= Resultados esperados

Ao término deste trabalho, espera-se atingir os seguintes resultados:
1. *Análise de Técnicas:* Produzir uma análise crítica das técnicas de teste utilizadas pelos desenvolvedores de frameworks (em particular, o _Qiskit Machine Learning_), avaliando sua real adequação para garantir a qualidade de programas quânticos estocásticos.
2. *Diretrizes para Desenvolvedores:* Fornecer um guia ou conjunto de diretrizes voltadas para desenvolvedores e engenheiros de software de programas quânticos, indicando as técnicas e padrões de arquitetura de testes mais adequados para validar aspectos quânticos complexos de forma robusta e escalável.

= Cronograma

O projeto será desenvolvido ao longo do semestre letivo. As atividades foram divididas quinzenalmente de acordo com a sequência estabelecida pela metodologia.

#{
  show "X": strong(sym.times)
  let months = ("Ago", "Set", "Out", "Nov")
  let activities = (
    [Revisão bibliográfica e estudo do módulo `ast`],
    [Desenvolvimento do analisador estático front-end],
    [Identificação e extração de testes do Qiskit ML],
    [Análise das técnicas e aspectos quânticos testados],
    [Redação do relatório e das diretrizes propostas],
    [Revisão final e entrega do trabalho monográfico],
  )
  let schedule = (
    ([ ], [X], [X], [ ], [ ], [ ], [ ], [ ]),
    ([ ], [ ], [ ], [X], [X], [ ], [ ], [ ]),
    ([ ], [ ], [ ], [ ], [ ], [X], [X], [ ]),
    ([ ], [ ], [ ], [ ], [ ], [ ], [X], [ ]),
    ([ ], [ ], [ ], [ ], [ ], [ ], [ ], [X]),
    ([ ], [ ], [ ], [ ], [ ], [ ], [ ], [X]),
  )
  psg.table(
    caption: [Cronograma de atividades],
    source: none,
    columns: (auto, ..months.map(_ => (1fr, 1fr)).flatten()),
    align: (left, ..months.map(_ => (center, center)).flatten()),
    header: (
      table.cell(rowspan: 2, align: horizon)[Atividades / Quinzenas],
      ..months.map(table.cell.with(colspan: 2)),
      ..months.map(_ => ([1], [2])).flatten(),
    ),
    activities.zip(schedule),
  )
}

= Observação sobre o uso de Inteligência Artificial

Declara-se que foram utilizadas ferramentas de Inteligência Artificial generativa (_Gemini 3.1 Pro_, _GitHub Copilot_) para auxiliar na coleta de dados, estudos e revisões sobre os temas trabalhados, bem como na estruturação e refinamento textual deste plano de atividades. Todo o conteúdo foi revisado e validado pelo autor, sendo de responsabilidade integral deste.

#psg.references()
#psg.bibliography()
