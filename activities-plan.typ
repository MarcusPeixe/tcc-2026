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
  title: "Título do trabalho: subtítulo do trabalho",
  location: "São Paulo",
  date: "2026",

  preamble: [
    Plano de atividades apresentado como parte dos requisitos necessários para cumprimento da disciplina ACH201X -- Projeto Supervisionado ou de Graduação X.
  ],
  advisor: [Orientador: Prof. Dr. Marcos Lordello Chaim],

  abstract: [
    Escreva aqui o texto do seu resumo... (redigido em parágrafo único, no máximo em uma página, contendo no "máximo 500 palavras", e apresentando um resumo de todos o seu trabalho, incluindo objetivos, metodologia, resultados e conclusões; não inclua apenas a contextualização até chegar nos objetivos, é importante fazer um resumo de todos os capítulos do texto, até chegar à conclusão). #lorem(40)
  ],
  group-project-specifities: [
    Em caso de projeto em grupo, mencionar aqui as características particulares do seu trabalho e como ele complementa ou se correlaciona ao projeto geral. Use de 8 a 10 linhas.
  ],
  keywords: ("Palavra1", "Palavra2", "Palavra3"),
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

O problema a ser abordado pelo aluno durante a realização do projeto deve ser apresentado de maneira a formar uma ideia bem clara da sua definição, do seu contexto e da relevância do mesmo para a área de Sistemas de Informação. É importante ressaltar os aspectos práticos e teóricos que justifiquem o projeto proposto. Sugestão de parágrafos:

Motivação: qual é o objeto de estudo? Qual é a importância do objeto de estudo? Quais são as pesquisas já desenvolvidas sobre o objeto de estudo?

Justificativa: existe uma lacuna na literatura? Existe alguma oposição/dúvida ao que é dito na literatura? Existe alguma pergunta para responder? É continuação de alguma abordagem da literatura?

Obs.: No caso de ser um plano para projeto em grupo, deve ficar claro qual é o projeto geral, como foi dividido (quantos e quais subprojetos) e como o subprojeto apresentado nesse plano se encaixa no projeto geral. Todas as seções daqui em diante são específicas do subprojeto que compete ao aluno autor deste plano.

= Objetivos

O *objetivo geral* é o propósito final do trabalho. Deve estar diretamente associado ao problema apresentado. É importante delimitar bem esse item para que o projeto não aborde mais do que seja possível desenvolver no período previsto. Esse objetivo deve estar claro, sem apresentação de termos vagos e ambiguidades. Todo objetivo deve ser passível de ser verificado, ou seja, ao final da execução do seu projeto (no final do semestre), o avaliador deverá ser capaz de ver, na monografia final, elementos que confirmem a execução desse objetivo. O proponente deve especificar quais serão os meios de atestar que o objetivo foi alcançado. Por exemplo: é objetivo do trabalho ser melhor do que outro trabalho? É objetivo ser comparável? O desenvolvimento pretendido deve chegar em que ponto e com qual qualidade? Defina o seu objetivo usando apenas conceitos já abordados na apresentação do problema.

Opcionalmente, o proponente pode apresentar *objetivos específicos*. Esse item deve possuir um caráter mais concreto e granular, apresentando metas que possibilitem alcançar o objetivo geral. Objetivos específicos devem seguir a mesma regra de elaboração do objetivo geral, ou seja, devem ser verificáveis e expressar propósitos. Não se trata de enumerar atividades a serem realizadas. Atividades são apresentadas na seção do cronograma. Os objetivos específicos são, geralmente, listados na forma de itens. Em geral, não se estabelece muitos objetivos específicos, principalmente por ser um projeto de pesquisa de curta duração (um semestre ou um ano).
- Primeiro objetivo específico ...
- Segundo objetivo específico ...

= Materiais e métodos

Esse item descreve COMO o projeto será executado. Deve-se apresentar o método/abordagem/procedimentos que serão utilizados para atingir os objetivos do projeto juntamente com a descrição dos recursos humanos ou materiais e tecnológicos necessários. É no método também que nós caracterizamos a pesquisa de forma metodológica. Por exemplo: trata-se de uma pesquisa formal ou empírica, pura ou aplicada, teoria ou prática? Ela tem objetivos: descritivos ou explicativos, ou metodológicos ou intervencionista? Usa procedimentos de pesquisa experimental, ou documental, ou é um estudo de caso, ou é uma pesquisa participante, usa ciência de projeto? A abordagem de avaliação é quantitativa, qualitativa ou quali-quantitativa? A pesquisa usa análise de conteúdo ou análise de discurso?

Além disso, informações sobre métodos e materiais técnicos são necessárias: qual o arcabouço teórico da computação/sistemas de informação é utilizado? Se for o caso, qual linguagem de programação e plataforma serão utilizadas? Será feito o levantamento de dados ou experimentos? Como serão realizados? Quais métodos de análise e avaliação serão aplicados. Seu orientador poderá acrescentar requisitos nessa lista.

= Resultados esperados

Os resultados esperados estão diretamente relacionados aos objetivos e devem envolver aspectos teóricos e práticos. Duas questões devem ser consideradas aqui: (a) artefatos que você espera gerar com o seu projeto; (b) impactos que seus artefatos gerarão para a pesquisa científica ou para a sociedade que tem interesse na pesquisa que você está desenvolvendo.

= Cronograma

Aqui você deve enumerar as atividades previstas para alcançar os objetivos, considerando o que você já explicou em relação ao método e aos materiais, e estipular o período para a execução de cada uma das atividades. Você sempre pode trazer mais informações sobre as atividades, se achar que isso pode ajudar o avaliador a entender o seu projeto. O cronograma tem o propósito de servir como instrumento de controle para o desenvolvimento do projeto, tanto para você, quanto para seu orientador e para os avaliadores que acompanharão o seu projeto.

#{
  show "@": strong(sym.times)
  let months = ("Agosto", "Setembro", "Outubro", "Novembro")
  let activities = (
    [Entrega do plano de atividades],
    [Atividade $2$ ...],
    [Atividade $3$ ...],
    [Atividade $n - 2$ ...],
    [Atividade $n - 1$ ...],
    [Entrega do trabalho monográfico],
  )
  let schedule = (
    ([ ], [@], [ ], [ ], [ ], [ ], [ ], [ ]),
    ([ ], [ ], [ ], [ ], [ ], [ ], [ ], [ ]),
    ([ ], [ ], [ ], [ ], [ ], [ ], [ ], [ ]),
    ([ ], [ ], [ ], [ ], [ ], [ ], [ ], [ ]),
    ([ ], [ ], [ ], [ ], [ ], [ ], [ ], [ ]),
    ([ ], [ ], [ ], [ ], [ ], [ ], [ ], [ ]),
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

#psg.references()

// == Referências bibliográficas

// Referências bibliográficas dizem respeito apenas aos itens bibliográficos citados no texto. Você deve seguir as normas da ABNT para escrever suas referências (referente a citações no texto).

#psg.bibliography()

// == Bibliografia

// Bibliografia -- ou Referências -- é uma listagem de todas as obras consultadas para a elaboração das ideias apresentadas no texto. Deve-se ainda indicar aqui as obras a serem consultadas durante a realização do projeto (previsão).

// Você deve seguir as normas da ABNT para escrever as referências de bibliografia consultada.

// Dicas:
// + O Google Acadêmico possui um link para gerar referências bibliográficas em vários formatos, inclusive ABNT.
// + As diretrizes da USP para a elaboração de teses/dissertações traz exemplos de como formatar as referências em ABNT, veja em https://dx.doi.org/10.11606/9786598386221.



// = Citações

// A @figure-example também apresenta um exemplo de como incluir em "Fonte:" uma citação para um trabalho já publicado. Nesse caso, use sempre o "prose".

// #psg.figure(
//   image("assets/figura-exemplo.png"),
//   caption: [Exemplo de título de ilustração do tipo figura, que pode ser maior para apresentar mais explicações sobre o conteúdo da figura, se for o caso; e com exemplo de citação a um trabalho já publicado, seja do próprio autor ou de outro autor],
//   source: psg.prose("teste3"),
// ) <figure-example>

// Atenção ao fazer citações a referências para garantir o uso da forma correta, considerando os seguintes exemplos:

// - Se desejar que uma citação a uma referência apareça no final da frase, use com o comando "cite". Exemplo: "Tal coisa é muito melhor do que aquela outra coisa #psg.cite("teste1", "teste2")".
// - Se desejar que uma citação a uma referência apareça no meio da frase, como parte da própria frase, use o comando "prose". Exemplo: "De acordo com #psg.prose("teste3"), tal coisa é muito melhor do que aquela outra coisa."
// - *Atenção* - nunca usar o comando "cite" para citações a referências que aparecem no meio da frase, como parte da própria frase. Exemplo - nunca fazer assim: "De acordo com #psg.cite("teste3"), tal coisa é muito melhor do que aquela outra coisa."

// Citações diretas com mais de três linhas (citações longas) devem ser destacadas com recuo de 4 cm, fonte menor e espaçamento simples, sem aspas, com a citação ao final:

// #psg.quote(citation: psg.prose("teste3"))[
//   #lorem(45)
// ]

// O @algorithm-example é um exemplo de como apresentar ilustrações de acordo com essa norma.

// #psg.algorithm(
//   caption: [Exemplo de título de ilustração do tipo algoritmo, que pode ser maior para apresentar mais explicações sobre o conteúdo do algoritmo, se for o caso],
//   source: psg.myself,
//   [*procedure* #smallcaps[MyProcedure]],
//   $#h(1em) p a s s o-1$,
//   $#h(1em) p a s s o-2$,
//   $#h(1em) p a s s o-3$,
//   $#h(1em) .$,
//   $#h(1em) .$,
//   $#h(1em) p a s s o-n$,
//   [*end procedure*],
// ) <algorithm-example>

// Usar sempre tamanho de fonte 12, com as seguintes exceções: tamanho de fonte 10 para citações longas (com mais de três linhas), notas de rodapé, legendas de ilustração e de tabela, fontes de ilustração e de tabela, números de página; e tamanho de fonte maiores para títulos de seção.

// Usar sempre espaçamento entre linhas de 1,5 linhas, com as seguintes exceções: espaçamento entre linhas "simples" para citações longas (com mais de três linhas), notas de rodapé, referências, resumos (em vernáculo e em língua estrangeira), legendas de ilustração e de tabela, fontes de ilustração e de tabela, ficha catalográfica, natureza do trabalho, grau pretendido, nome da instituição a que é submetido, e área de concentração; e espaçamento entre linhas "duplo" para equações e fórmulas e para separação das referências entre si.

// Para toda ilustração, deve ser apresentada também obrigatoriamente sua fonte (mesmo quando a fonte é o próprio autor do trabalho). A fonte deve apresentada na parte inferior da ilustração e ser informada no seguinte formato: palavra "Fonte", seguida pelo caractere dois pontos ":", seguido por um caractere de espaço, seguido pela citação de onde a ilustração foi obtida (conforme regras de citação da norma ABNT) ou seguido pelo nome completo do autor do trabalho, por uma vírgula e pelo ano de elaboração do trabalho, em fonte com tamanho 10, sem negrito, sem itálico, sem ponto final, e em espaçamento simples.

// As seções primárias são as principais divisões do texto, denominadas informalmente de "capítulos". As seções primárias podem ser divididas em seções secundárias; e as secundárias em terciárias, em formatação distinta. Não divida o texto mais do que a terceira ordem; ou seja, evite criar seções de profundidade quatro ou cinco.

// Todos títulos, de todas as seções, de todos os níveis, devem ter sempre tamanho 12. O que muda é a formatação, conforme segue abaixo. A formatação adotada para este _template_ em particular é a seguinte:

// - Seções primárias: *negrito*.
// - Seções secundárias: _itálico_.
// - Seções terciárias: regular.
// - Seções quartenárias: [não usar].
// - Seções quinárias: [não usar].

// São empregados algarismos arábicos na numeração. O "indicativo" de uma seção precede o título ou a primeira palavra do texto, se não houver título, separado por um espaço.

// == Referências bibliográficas e citações às referências bibliográficas

// A norma é bastante complexa e extensa em relação às regras de referências bibliográficas e citações às referências bibliográficas, não sendo possível fazer um resumo aqui. Assim, é necessário fazer uma consulta às normas detalhadas.

// As referências devem ser apresentadas em ordem alfabética, com as citações no texto obedecendo ao sistema autor-data. Todos os documentos relacionados nas Referências devem ser citados no texto, assim como todas as citações do texto devem constar nas Referências.
