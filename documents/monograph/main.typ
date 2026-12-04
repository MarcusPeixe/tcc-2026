#import "@preview/classic-ppgsi:0.1.0" as ppgsi

#show: ppgsi.thesis.with(
  logo: image("assets/usp-logo.svg", width: 4cm),
  institution: [
    UNIVERSIDADE DE SÃO PAULO

    ESCOLA DE ARTES, CIÊNCIAS E HUMANIDADES

    CURSO DE BACHARELADO EM SISTEMAS DE INFORMAÇÃO
  ],

  author: (given: "Marcus Vinícius Araújo", surname: "Peixoto"),

  title: "Análise Estática de Testes de Software Quântico: Um Estudo de Caso no Framework Qiskit Machine Learning",
  title-en: "Static Analysis of Quantum Software Testing: A Case Study on the Qiskit Machine Learning Framework",
  location: "São Paulo",
  date: "2026",
  bibliography: read("referencias.bib"),
  catalog-card: none,
  preamble: [
    Versão preliminar

    Monografia apresentada à Escola de Artes, Ciências e Humanidades da Universidade de São Paulo como requisito parcial para a obtenção do título de Bacharel em Sistemas de Informação, na disciplina ACH2018 -- Projeto Supervisionado ou de Graduação II.
  ],
  advisor: [Orientador: Prof. Dr. Marcos Lordello Chaim],
  co-advisor: [],
  dedication: none,
  acknowledgments: none,
  epigraph: none,
  abstract: (
    pt-br: (
      body: [A computação quântica introduz paradigmas computacionais distintos da computação clássica, como sobreposição de estados, entrelaçamento entre _qubits_ e medições inerentemente estocásticas, exigindo novas abordagens de Engenharia de Software e validação. Este trabalho investiga como o _framework_ Qiskit Machine Learning testa programas híbridos clássico-quânticos, por meio de um analisador estático em Python construído sobre o módulo nativo `ast` (_Abstract Syntax Tree_). A análise abrange todos os 80 arquivos de teste do repositório, classificando 803 asserções em testes unitários, de integração de componentes e de sistema, bem como verificando os regimes de execução, tolerâncias numéricas e cobertura de fenômenos quânticos. Os resultados evidenciam a predominância de execução determinística em vetor de estado exato (37,2% das asserções baseadas em igualdade exata contra 20,7% em tolerância aproximada), a ausência completa de testes de hipóteses estatísticas e de modelos de ruído, além do uso de tolerâncias numéricas _ad hoc_ que, em casos pontuais, mascaram defeitos ou empregam incorretamente parâmetros posicionais da biblioteca NumPy. Por fim, propõe-se um conjunto de sete diretrizes práticas para orientar desenvolvedores na criação de testes robustos para programas quânticos.],
      keywords: ("Computação Quântica", "Teste de Software", "Qiskit Machine Learning", "Análise Estática", "AST"),
    ),
    en-us: (
      body: [Quantum computing introduces computational paradigms that differ fundamentally from classical software, including state superposition, qubit entanglement, and inherently stochastic measurements, demanding adapted software engineering and verification techniques. This work investigates how the Qiskit Machine Learning framework tests hybrid classical-quantum programs by developing a Python static analyzer built upon the native `ast` (Abstract Syntax Tree) module. The analysis covers all 80 test files in the repository, categorizing 803 assertions across unit, component-integration, and system-integration layers while examining execution regimes, numerical tolerances, and coverage of quantum phenomena. Results reveal a strong reliance on deterministic exact-statevector simulation (37.2% exact equality assertions versus 20.7% approximate numeric checks), the complete absence of formal statistical hypothesis testing and noise models, and the use of ad-hoc numerical tolerances that can mask regressions or misuse NumPy positional parameters. Finally, the monograph proposes seven practical guidelines for building robust test suites for quantum software.],
      keywords: ("Quantum Computing", "Software Testing", "Qiskit Machine Learning", "Static Analysis", "AST"),
    ),
  ),
  acronyms: (
    "abnt": (short: "ABNT", long: "Associação Brasileira de Normas Técnicas"),
    "api": (short: "API", long: "Interface de Programação de Aplicações (Application Programming Interface)"),
    "ast": (short: "AST", long: "Árvore de Sintaxe Abstrata (Abstract Syntax Tree)"),
    "cobyla": (short: "COBYLA", long: "Constrained Optimization BY Linear Approximation"),
    "ddt": (short: "DDT", long: "Data-Driven Tests"),
    "each": (short: "EACH", long: "Escola de Artes, Ciências e Humanidades"),
    "nisq": (short: "NISQ", long: "Noisy Intermediate-Scale Quantum"),
    "psd": (short: "PSD", long: "Semidefinida Positiva (Positive Semi-Definite)"),
    "qml": (short: "QML", long: "Aprendizado de Máquina Quântico (Quantum Machine Learning)"),
    "qnn": (short: "QNN", long: "Rede Neural Quântica (Quantum Neural Network)"),
    "qsvc": (short: "QSVC", long: "Quantum Support Vector Classifier"),
    "spsa": (short: "SPSA", long: "Simultaneous Perturbation Stochastic Approximation"),
    "svm": (short: "SVM", long: "Máquina de Vetores de Suporte (Support Vector Machine)"),
    "usp": (short: "USP", long: "Universidade de São Paulo"),
    "vqc": (short: "VQC", long: "Variational Quantum Classifier"),
    "vqr": (short: "VQR", long: "Variational Quantum Regressor"),
  ),
  symbols: (
    ([$psi$], [Vetor de estado quântico ($|psi chevron.r$)]),
    ([$Phi^+$], [Estado de Bell maximamente emaranhado ($1\/sqrt(2)(|00 chevron.r + |11 chevron.r)$)]),
    ([$N$], [Número de execuções (_shots_) de um circuito quântico]),
    ([$chi^2$], [Estatística qui-quadrado para testes de aderência]),
    ([$cal(O)$], [Notação assintótica de complexidade]),
    ([$sigma$], [Desvio padrão amostral]),
  ),
  list-algorithms: false,
)

= Introdução

A computação clássica tem sustentado o desenvolvimento científico e tecnológico moderno por décadas, mas enfrenta limitações estruturais diante de problemas combinatórios, de otimização e de simulação física cuja complexidade escala exponencialmente. Nesse cenário, a computação quântica consolida-se como um paradigma alternativo capaz de explorar princípios da mecânica quântica -- especificamente a sobreposição de estados, o entrelaçamento entre _qubits_ e a interferência de amplitudes -- para processar informação de maneira fundamentalmente distinta #ppgsi.cite("murillo2024"). Entre as áreas mais promissoras de aplicação destaca-se o @qml, que combina circuitos quânticos parametrizados com métodos clássicos de otimização e aprendizado estatístico #ppgsi.cite("biamonte2017quantum", "schuld2021machine").

Apesar do rápido amadurecimento de _frameworks_ de programação quântica, como o Qiskit, a consolidação de práticas de Engenharia de Software específicas para esses sistemas permanece em estágio inicial #ppgsi.cite("miranskyy2019software"). No teste de software clássico, parte-se comumente da premissa de que funções determinísticas podem ser inspecionadas passo a passo e validadas por igualdade exata entre a saída obtida e um oráculo conhecido. Em programas quânticos, contudo, a leitura do sistema provoca o colapso da sobreposição em um resultado binário clássico, e execuções repetidas sob número finito de medições (_shots_) produzem estimativas intrinsecamente estocásticas #ppgsi.cite("huang2019statistical"). Consequentemente, a verificação de algoritmos quânticos demanda estratégias adaptadas, tais como asserções aproximadas por intervalo numérico, testes estatísticos de aderência ou verificações de invariantes físicos e algébricos.

Diante dessa lacuna, esta monografia investiga empiricamente como os próprios desenvolvedores de um _framework_ de produção testam software híbrido clássico-quântico. Toma-se como estudo de caso o repositório Qiskit Machine Learning #ppgsi.cite("qiskit_ml"), desenvolvido originalmente no ecossistema IBM Quantum e mantido pela comunidade Qiskit. O estudo é conduzido no âmbito da @each da @usp, em conformidade com as normas da @abnt adotadas pelo curso de Sistemas de Informação.

O objetivo geral deste trabalho é analisar como o Qiskit Machine Learning testa seu código-fonte, avaliando em que medida as estratégias empregadas validam adequadamente fenômenos quânticos como sobreposição, entrelaçamento e estocasticidade, tanto em testes unitários quanto em testes de integração. Para atingir esse propósito, estabelecem-se quatro objetivos específicos:

+ Desenvolver um analisador estático em Python, empregando o módulo nativo `ast` #ppgsi.cite("python_ast") sob arquitetura inspirada no _front-end_ de compiladores, para mapear e extrair sistematicamente estruturas de teste, asserções, tolerâncias e configurações de execução quântica.
+ Extrair de forma automatizada e reprodutível todos os testes presentes na suíte do Qiskit Machine Learning.
+ Classificar e analisar qualitativamente os testes extraídos, diferenciando camadas unitárias e de integração e verificando como os regimes de execução (exato ou amostrado) influenciam o uso de asserções.
+ Elaborar uma análise crítica da adequação das técnicas observadas e propor um conjunto formal de diretrizes para orientar desenvolvedores na construção de testes eficazes para programas quânticos.

O restante desta monografia está estruturado em seis capítulos subsequentes. O Capítulo 2 apresenta a fundamentação teórica sobre computação quântica, @qml, desafios do teste de software quântico e análise estática com @ast. O Capítulo 3 descreve a metodologia, a evolução dos protótipos até o analisador final em cinco dimensões e a taxonomia adotada. O Capítulo 4 expõe os resultados quantitativos e estruturais obtidos sobre os 80 arquivos de teste analisados. O Capítulo 5 discute criticamente a adequação das funções de teste, destacando discrepâncias entre testes unitários e de integração, além de defeitos reais identificados em oráculos da suíte. O Capítulo 6 consolida sete diretrizes práticas para testes de software quântico e o Capítulo 7 apresenta as conclusões, limitações e trabalhos futuros.

= Fundamentação Teórica

== Computação Quântica e Aprendizado de Máquina Quântico

Enquanto o bit clássico assume exclusivamente os valores $0$ ou $1$, a unidade básica da computação quântica, o _qubit_, é descrita por um vetor unitário no espaço de Hilbert bidimensional $CC^2$. Conforme formalizado em #ppgsi.prose("schuld2021machine"), um estado puro de um _qubit_ escreve-se como uma combinação linear normalizada dos estados da base computacional:

$ |psi chevron.r = alpha |0 chevron.r + beta |1 chevron.r, quad "com" alpha, beta in CC "e" |alpha|^2 + |beta|^2 = 1 $

A propriedade de sobreposição permite que um registrador de $n$ _qubits_ represente simultaneamente $2^n$ amplitudes complexas. Quando portas quânticas unitárias são aplicadas a múltiplos _qubits_ -- por exemplo, uma porta Hadamard ($H$) seguida de uma porta controlada `CNOT` (`CX`) -- gera-se o estado de Bell $|Phi^+ chevron.r$:

$ |Phi^+ chevron.r = 1 / sqrt(2) (|00 chevron.r + |11 chevron.r) $

Esse estado exibe entrelaçamento quântico: não pode ser fatorado como o produto tensorial de estados individuais de cada _qubit_, implicando correlações perfeitas entre suas medições. Ao realizar uma medição projetiva na base computacional, o estado colapsa para uma cadeia clássica $x in {0, 1}^n$ com probabilidade dada pela regra de Born, $P(x) = |alpha_x|^2$. Em computadores quânticos reais ou simuladores baseados em amostragem, o circuito deve ser executado $N$ vezes (_shots_) para estimar probabilidades empíricas $hat(p)_x = c_x \/ N$ ou valores esperados de observáveis hermitianos $chevron.l psi | O | psi chevron.r$ #ppgsi.cite("huang2019statistical").

No contexto de @qml, modelos híbridos clássico-quânticos combinam mapas de características (_feature maps_) $U_Phi(x)$, que codificam vetores de entrada clássicos em estados quânticos, com circuitos variacionais parametrizados (_ansätze_) $W(theta)$ ajustados por otimizadores clássicos #ppgsi.cite("biamonte2017quantum", "schuld2021machine"). No Qiskit Machine Learning #ppgsi.cite("qiskit_ml"), essa arquitetura materializa-se em componentes como @qnn (`EstimatorQNN` e `SamplerQNN`), _kernels_ quânticos baseados em fidelidade (`FidelityQuantumKernel` e `FidelityStatevectorKernel`) e algoritmos completos de classificação e regressão, tais como @vqc, @vqr e @qsvc, integrados frequentemente a bibliotecas clássicas como _scikit-learn_ e PyTorch.

== Desafios do Teste de Software Quântico

A transposição direta de práticas clássicas de teste para programas quânticos esbarra em obstáculos fundamentais documentados na literatura recente de Engenharia de Software Quântico #ppgsi.cite("miranskyy2019software", "murillo2024"):

- *Colapso de estado e não clonagem:* O teorema da não clonagem impede copiar arbitrariamente um estado desconhecido $|psi chevron.r$ para inspeção intermediária, e qualquer medição destrói a sobreposição. Diferentemente de depuradores clássicos, não é possível inserir asserções de estado interno em hardware real sem alterar a computação #ppgsi.cite("huang2019statistical").
- *Estocasticidade intrínseca e erro de amostragem:* Sob $N$ medições finitas, a variância de uma estimativa binomial ou de um valor esperado escala tipicamente segundo o erro padrão $cal(O)(1 \/ sqrt(N))$. Por isso, asserções de igualdade estrita (`actual == expected`) tendem a falhar mesmo em implementações corretas, exigindo comparações por intervalos de tolerância ou testes estatísticos de distribuição #ppgsi.cite("ali2021assessing", "wang2021quito").
- *Dependência de base na verificação de entrelaçamento:* A observação das probabilidades na base computacional ($Z$) frequentemente é insuficiente para certificar fenômenos quânticos genuínos. O estado emaranhado $|Phi^+ chevron.r$ produz $P(00) = 0,5$ e $P(11) = 0,5$ na base $Z$; entretanto, uma mistura estatística puramente clássica $rho_"mix" = 1\/2 |00 chevron.r chevron.l 00| + 1\/2 |11 chevron.r chevron.l 11|$ gera exatamente a mesma distribuição marginal e conjunta nessa base, sem possuir coerência de fase ou entrelaçamento. Validar entrelaçamento exige medições em bases complementares, testemunhas de entrelaçamento ou análise da matriz densidade reduzida em simuladores.
- *O problema do oráculo quântico:* Como a simulação clássica exata de um circuito genérico de $n$ _qubits_ requer memória e tempo exponenciais $cal(O)(2^n)$, torna-se inviável obter oráculos independentes para circuitos grandes #ppgsi.cite("murillo2024"). As suítes recorrem a circuitos pequenos com solução analítica fechada, simuladores de vetor de estado, testes diferenciais ou propriedades matemáticas invariantes #ppgsi.cite("honarvar2020property").
- *Ruído de hardware e transpilação:* Dispositivos @nisq introduzem erros de porta, decoerência e erros de leitura. Além disso, a transpilação mapeia _qubits_ lógicos para _qubits_ físicos e adiciona _qubits_ auxiliares, podendo introduzir defeitos sutis de indexação no pós-processamento caso as strings de bits retornadas não sejam devidamente marginalizadas #ppgsi.cite("paltenghi2022bugs").
- *Complexidade híbrida em QML:* Algoritmos variacionais acoplam circuitos estocásticos a otimizadores iterativos clássicos (como @cobyla e @spsa) e cálculos de gradiente (como deslocamento de parâmetros -- _parameter-shift_ -- ou diferenças finitas). Isso sobrepõe múltiplas fontes de não determinismo: geração de conjuntos de dados, inicialização de pesos, amostragem por _shots_ e convergência numérica.

Estudos empíricos e ferramentas especializadas reforçam a gravidade dessas questões. #ppgsi.prose("paltenghi2022bugs") analisaram defeitos reais em plataformas quânticas (incluindo Qiskit) e evidenciaram falhas recorrentes ligadas à semântica de portas, ordem de _qubits_ e integração clássico-quântica. De modo complementar, #ppgsi.prose("fortunato2022qmutpy") demonstraram, com a ferramenta de teste de mutação QMutPy para Qiskit, que asserções excessivamente frouxas deixam passar mutantes quânticos não triviais, motivando o desenvolvimento de geradores guiados por cobertura probabilística #ppgsi.cite("ali2021assessing", "wang2021quito") e asserções baseadas em propriedades #ppgsi.cite("honarvar2020property").

== Análise Estática Baseada em Árvores de Sintaxe Abstrata

A análise estática consiste em examinar propriedades de um programa a partir de seu código-fonte sem executá-lo, apoiando-se na representação sintática hierárquica construída pelo _front-end_ de compiladores #ppgsi.cite("aho2006compilers", "nielson2015principles"). Na linguagem Python, o módulo nativo `ast` realiza a análise léxica e sintática de arquivos `.py`, convertendo o texto em uma @ast composta por nós tipados (como `ClassDef`, `FunctionDef`, `Call` e `Assert`) #ppgsi.cite("python_ast").

O emprego do padrão _Visitor_ (`ast.NodeVisitor`) permite percorrer toda a suíte de testes de um repositório com precisão estrutural superior a buscas por expressões regulares, pois preserva o escopo léxico (classe, método, decoradores e argumentos nomeados ou posicionais de cada chamada). Embora a análise estática não meça a taxa de falha dinâmica em tempo de execução nem substitua testes de mutação, ela fornece um mapeamento exaustivo e reprodutível de como as asserções, tolerâncias, sementes aleatórias e primitivas quânticas são efetivamente escritas pelos desenvolvedores em larga escala.

= Metodologia e Desenvolvimento do Analisador Estático

== Caracterização do Estudo de Caso: Qiskit Machine Learning

A investigação adotou como objeto de estudo o código-fonte do repositório `qiskit-machine-learning` #ppgsi.cite("qiskit_ml"), congelado localmente no _commit_ `3bdcce7` (marcação `0.9.0-23-g3bdcce7`). O diretório `test/` desse repositório reúne 80 arquivos Python distribuídos entre a raiz de testes (5 arquivos) e 11 subdiretórios temáticos que cobrem desde blocos básicos (circuitos, primitivas, fidelidades, gradientes, otimizadores, conjuntos de dados e utilitários) até componentes integrados (conectores PyTorch, _kernels_ e redes neurais quânticas) e algoritmos completos de aprendizado e inferência.

== Evolução do Analisador Estático em Python

Em uma etapa exploratória inicial, foram desenvolvidos dois protótipos em Python com o módulo `ast`: os scripts `src/get-all-tests.py` e `src/get-all-asserts.py`. Esses protótipos permitiram listar métodos prefixados por `test_` e extrair chamadas no formato `self.assert*` dentro de classes `Test*`, gerando um inventário preliminar. Contudo, a inspeção comparativa do código-fonte revelou cinco pontos cegos críticos nos protótipos iniciais, sintetizados no Quadro 1.

#ppgsi.frame(
  caption: [Limitações identificadas nos protótipos iniciais de análise estática em comparação ao analisador final],
  source: ppgsi.myself,
  columns: (3.8cm, 5.2cm, 5.5cm),
  align: left,
  header: ([Limitação do protótipo], [Impacto observado na suíte], [Correção implementada em `analyze_tests.py`]),
  ([Padrão de busca `*/**/*.py`], [Ignora os 5 arquivos localizados diretamente na raiz de `test/`, incluindo `test_readme_sample.py`.], [Uso de `target_dir.rglob("*.py")` para varredura completa dos 80 arquivos.]),
  ([Filtro exclusivo para `self.assert*`], [Omitiu 155 asserções da biblioteca NumPy (`np.testing.assert_allclose`, `assert_array_almost_equal`, etc.), 1 `assert` nativo e 2 asserções de _mock_.], [Normalização de chamadas por nome qualificado, abrangendo `unittest`, `np.testing`, `assert_allclose` importado e `ast.Assert`.]),
  ([Visita restrita a `Test*` e `test_*`], [Deixou de contabilizar 45 asserções situadas em 11 métodos auxiliares (como `_verify_qnn` e `_test_network_passes`).], [Visita em passagem única com pilha de escopo (`class_stack` e `func_stack`), rastreando métodos de teste e auxiliares.]),
  ([Opacidade em `assertTrue` e `assertFalse`], [Classificava como booleanas comuns 23 verificações numéricas encapsuladas (ex.: `assertTrue(np.allclose(...))`).], [Inspeção da expressão interna de chamadas booleanas para separar `boolean_numeric_check`.]),
  ([Ausência de contexto de execução e `@ddt`], [Não identificava parametrizações nem distinguia modo exato de execução com _shots_.], [Extração de decoradores `@ddt`/`@idata`, parâmetros de tolerância (`atol`, `rtol`, `delta`, `places`, `decimal`) e 30 indicadores quânticos/estatísticos.]),
)

Para superar essas limitações, foi construído o analisador definitivo `src/analyze_tests.py`, estruturado em biblioteca padrão do Python em um fluxo de cinco estágios, conforme ilustra a Figura 1. A partir da leitura dos 80 arquivos `.py`, o analisador constrói a @ast, percorre cada nó mantendo contexto de classe e função sem contagem dupla de definições aninhadas, classifica cada asserção em oito categorias semânticas, extrai argumentos de tolerância (sinalizando anomalias como valores não inteiros passados ao parâmetro `decimal`) e consolida indicadores de regime de execução e testes estatísticos em formatos estruturados JSON e Markdown.

#ppgsi.figure(
  ppgsi.cetz.canvas({
    import ppgsi.cetz.draw: *
    let steps = (
      (0, [Arquivos `.py` \ (`test/`, $n=80$)], rgb("#e6f0fa")),
      (3.0, [`ast.parse` \ (Árvore Sintática)], rgb("#ececec")),
      (6.0, [`SuiteVisitor` \ (Escopo + @ddt)], rgb("#e8f5e9")),
      (9.0, [Extrator Semântico \ (8 categorias + tol.)], rgb("#fff3e0")),
      (12.0, [Relatórios \ (JSON / Markdown)], rgb("#f3e5f5")),
    )
    for idx in range(steps.len()) {
      let (x, lbl, fillc) = steps.at(idx)
      rect((x, -0.7), (x + 2.4, 0.7), fill: fillc, stroke: 0.6pt, radius: 0.12)
      content((x + 1.2, 0), text(size: 8.2pt, lbl))
      if idx < steps.len() - 1 {
        line((x + 2.45, 0), (x + 2.95, 0), mark: (end: ">"), stroke: 0.8pt)
      }
    }
  }),
  caption: [Fluxo de processamento do analisador estático baseado em AST (`src/analyze_tests.py`)],
  source: ppgsi.myself,
)

O Código 1 apresenta o núcleo da lógica de categorização semântica e extração de tolerâncias implementada em `src/analyze_tests.py`, responsável por diferenciar comparações exatas, numéricas aproximadas, limiares de desigualdade e expressões numéricas encapsuladas em asserções booleanas, além de detectar usos indevidos de `decimal` em ponto flutuante.

#ppgsi.code(
  caption: [Extração de tolerâncias e detecção de anomalias em `src/analyze_tests.py`],
  source: ppgsi.myself,
)[```python
def extract_tolerances(node: ast.Call, func_name: str) -> tuple[dict[str, str], str | None]:
    tolerances = {
        kw.arg: ast.unparse(kw.value)
        for kw in node.keywords
        if kw.arg in ("atol", "rtol", "delta", "places", "decimal")
    }
    suspicious = None
    if len(node.args) >= 3:
        pos_val = node.args[2]
        pos_src = ast.unparse(pos_val)
        if func_name in ("np.testing.assert_array_almost_equal", "np.testing.assert_almost_equal"):
            tolerances["pos_decimal"] = pos_src
            if isinstance(pos_val, ast.Constant) and isinstance(pos_val.value, float):
                suspicious = (
                    f"Non-integer positional decimal={pos_src} passed to {func_name}; "
                    f"effective tolerance is 1.5 * 10^(-{pos_src})"
                )
    return tolerances, suspicious
```]

== Taxonomia de Camadas, Asserções e Regimes de Execução

Embora o Qiskit Machine Learning não separe fisicamente seus testes em diretórios `unit/` e `integration/`, a organização modular de `test/` espelha as camadas arquiteturais da biblioteca, conformando uma pirâmide de testes em três níveis, ilustrada na Figura 2. Na base encontram-se os testes unitários (`circuit/`, `primitives/`, `state_fidelities/`, `gradients/`, `optimizers/`, `datasets/` e `utils/`), que validam componentes isolados com circuitos pequenos ou fórmulas fechadas. Na camada intermediária situam-se os testes de integração de componentes (`kernels/`, `neural_networks/` e `connectors/`), que acoplam mapas de características, transpiladores, primitivas e bibliotecas externas como PyTorch e _scikit-learn_. No topo encontram-se os testes de sistema e ponta a ponta (`algorithms/` e `test_readme_sample.py`), que executam fluxos completos de treinamento, inferência e avaliação em @qml.

#ppgsi.figure(
  ppgsi.cetz.canvas({
    import ppgsi.cetz.draw: *
    // Base - Unitario
    line((-5.0, 0), (5.0, 0), (3.6, 1.4), (-3.6, 1.4), close: true, fill: rgb("#dceefb"), stroke: 0.6pt)
    content((0, 0.7), text(size: 8.5pt)[*Camada 1 -- Testes Unitários* (`circuit/`, `primitives/`, `state_fidelities/`, `gradients/`, `optimizers/`, `datasets/`, `utils/`)])
    // Meio - Integracao de componentes
    line((-3.6, 1.4), (3.6, 1.4), (2.2, 2.8), (-2.2, 2.8), close: true, fill: rgb("#e6f4ea"), stroke: 0.6pt)
    content((0, 2.1), text(size: 8.5pt)[*Camada 2 -- Integração de Componentes* (`kernels/`, `neural_networks/`, `connectors/`)])
    // Topo - Sistema
    line((-2.2, 2.8), (2.2, 2.8), (0, 4.3), close: true, fill: rgb("#fef3c7"), stroke: 0.6pt)
    content((0, 3.35), text(size: 8.2pt)[*Camada 3 -- Sistema* \ (`algorithms/`, `README`)])
  }),
  caption: [Pirâmide de três camadas identificada na suíte de testes do Qiskit Machine Learning],
  source: ppgsi.myself,
)

Para analisar as funções de validação em todas as camadas, cada asserção extraída foi classificada em uma de oito categorias mutuamente exclusivas:
1. `exact_equality`: igualdade estrita (`assertEqual`, `assert_array_equal`, `assert_equal`, `assertListEqual`, `assertDictEqual`, `assertNotEqual`);
2. `approximate_numeric`: comparação numérica por tolerância (`np.testing.assert_allclose`, `assert_allclose`, `self.assertAlmostEqual`, `np.testing.assert_array_almost_equal`, `np.testing.assert_almost_equal`);
3. `exception_warning`: verificação de erros ou avisos esperados (`assertRaises`, `assertWarns`, `fail`);
4. `structural_type_membership`: checagem de tipo, nulidade, pertinência ou expressão regular (`assertIsInstance`, `assertIsNone`, `assertIsNotNone`, `assertIn`, `assertRegex`);
5. `threshold_inequality`: limiares de ordem (`assertGreater`, `assertLess`, `assertGreaterEqual`, `assertLessEqual`);
6. `boolean_numeric_check`: `assertTrue`, `assertFalse` ou `assert` envolvendo expressões como `np.allclose`, `np.isclose`, `abs(...) < tol` ou comparações relacionais vetoriais;
7. `boolean_general`: asserções booleanas sem conteúdo numérico de tolerância;
8. `mock_or_other`: asserções sobre objetos simulados (`assert_called_once_with`, `assert_not_called`).

Adicionalmente, o analisador rastreou 30 padrões lexicais associados ao regime de execução quântica (`QMLSampler`, `QMLEstimator`, `StatevectorSampler`, `StatevectorEstimator`, `GenericBackendV2`, `AerSimulator`, `NoiseModel`, `shots=`, `default_shots`, `random_seed`, `seed=`, `transpile`, `Statevector`) e a testes estatísticos (`chisquare`, `kstest`, `scipy.stats`, `pvalue`, `kl_div`, `wasserstein`, `hellinger`, `tvd`).

= Resultados da Análise do Repositório

== Visão Quantitativa Geral da Suíte de Testes

A execução de `src/analyze_tests.py` sobre o diretório `data/qiskit-machine-learning/test` mapeou a totalidade da suíte sem omissões. Conforme sintetiza a Tabela 1, os 80 arquivos Python organizam 69 classes de teste -- sendo mais da metade (35 classes, ou 50,7%) decorada com `@ddt` para execução parametrizada orientada a dados -- e 407 métodos `test_*` (dos quais 105 recebem casos via `@data` ou `@idata`). Ao todo, foram contabilizadas 803 asserções: 758 diretamente no corpo de métodos `test_*` (94,4%) e 45 encapsuladas em 11 funções auxiliares (5,6%).

#ppgsi.table(
  caption: [Métricas quantitativas globais da suíte de testes do Qiskit Machine Learning (_commit_ `3bdcce7`)],
  source: ppgsi.myself,
  columns: (8.5cm, 3cm, 3cm),
  align: (left, right, left),
  header: ([Métrica], [Quantidade], [Observação]),
  ([Arquivos `.py` em `test/`], [80], [11 subdiretórios + 5 na raiz]),
  ([Classes de teste (`Test*` / `*TestCase`)], [69], [35 decoradas com `@ddt` (50,7%)]),
  ([Métodos de teste (`def test_*`)], [407], [105 parametrizados (25,8%)]),
  ([Funções auxiliares com asserções], [11], [45 asserções (5,6% do total)]),
  ([Asserções em métodos `test_*`], [758], [94,4% do total]),
  ([Total de asserções extraídas], [803], [125 com tolerância explícita]),
)

Quando as 803 asserções são agrupadas segundo a taxonomia proposta, observa-se que a igualdade exata permanece como a estratégia predominante no repositório. A Tabela 2 detalha a distribuição absoluta, o percentual e as funções específicas observadas em cada categoria.

#ppgsi.table(
  caption: [Distribuição das 803 asserções extraídas por categoria e função específica],
  source: ppgsi.myself,
  columns: (4.2cm, 1.5cm, 1.8cm, 7cm),
  align: (left, right, right, left),
  header: ([Categoria], [Total], [Proporção], [Funções observadas (`contagem` / arquivos)]),
  ([Igualdade exata], [299], [37,2%], [`assertEqual` (255/37), `assert_array_equal` (25/7), `assertNotEqual` (8/3), `assert_equal` (5/3), `assertListEqual` (3/1), `assertDictEqual` (3/1)]),
  ([Aproximada numérica], [166], [20,7%], [`np.testing.assert_allclose` (81/12), `assertAlmostEqual` (41/13), `np.testing.assert_array_almost_equal` (22/17), `np.testing.assert_almost_equal` (11/4), `assert_allclose` (11/2)]),
  ([Exceção e aviso], [129], [16,1%], [`assertRaises` (121/33), `assertWarns` (4/4), `fail` (4/2)]),
  ([Booleana geral], [75], [9,3%], [`assertTrue` (58), `assertFalse` (16), `assert` nativo (1)]),
  ([Estrutural / tipo], [69], [8,6%], [`assertIsInstance` (22/12), `assertIsNone` (18/8), `assertIn` (16/6), `assertIsNotNone` (12/6), `assertRegex` (1/1)]),
  ([Limiar / desigualdade], [40], [5,0%], [`assertGreater` (17/8), `assertLess` (9/5), `assertGreaterEqual` (7/5), `assertLessEqual` (7/2)]),
  ([Booleana numérica], [23], [2,9%], [`assertTrue`/`False` com `np.allclose`, `np.isclose`, `abs(...) < tol` ou vetores relacionais]),
  ([_Mock_ / outras], [2], [0,2%], [`assert_called_once_with` (1), `assert_not_called` (1)]),
)

Mesmo somando as três categorias que verificam resultados numéricos não exatos -- aproximada numérica (166), limiares de desigualdade (40) e booleanas numéricas (23) -- atinge-se apenas 229 asserções, equivalentes a 28,5% de toda a suíte. A Figura 3 evidencia visualmente esse predomínio das verificações clássicas de igualdade exata e tratamento de exceções sobre as asserções voltadas a saídas estocásticas ou contínuas.

#ppgsi.figure(
  ppgsi.cetz.canvas({
    import ppgsi.cetz.draw: *
    let bars = (
      ("Igualdade exata", 299, "37,2%", rgb("#4c78a8")),
      ("Aproximada numérica", 166, "20,7%", rgb("#54a24b")),
      ("Exceção e aviso", 129, "16,1%", rgb("#f58518")),
      ("Booleana geral", 75, "9,3%", rgb("#9ecae9")),
      ("Estrutural / tipo", 69, "8,6%", rgb("#b279a2")),
      ("Limiar / desigualdade", 40, "5,0%", rgb("#e45756")),
      ("Booleana numérica", 23, "2,9%", rgb("#72b7b2")),
      ("Mock / outras", 2, "0,2%", rgb("#bab0ac")),
    )
    let max_val = 300.0
    let max_w = 6.8
    let row_h = 0.55
    for i in range(bars.len()) {
      let (label, val, pct, col) = bars.at(i)
      let y = (bars.len() - 1 - i) * row_h
      let w = (val / max_val) * max_w
      content((-0.2, y), anchor: "east", text(size: 8.5pt, label))
      rect((0, y - 0.18), (calc.max(w, 0.08), y + 0.18), fill: col, stroke: none)
      content((w + 0.15, y), anchor: "west", text(size: 8pt)[#val (#pct)])
    }
    line((0, -0.35), (0, bars.len() * row_h - 0.2), stroke: 0.6pt)
  }),
  caption: [Distribuição quantitativa das 803 asserções por categoria semântica],
  source: ppgsi.myself,
)

== Distribuição por Módulo e Camadas de Teste

A composição das asserções varia acentuadamente conforme o módulo analisado, refletindo a transição da base unitária para o topo de integração da pirâmide. A Tabela 3 apresenta o detalhamento completo por subdiretório.

#ppgsi.table(
  caption: [Distribuição de arquivos e categorias de asserção por subdiretório de `test/`],
  source: ppgsi.myself,
  columns: (2.7cm, 0.9cm, 1.0cm, 1.2cm, 1.1cm, 1.1cm, 1.1cm, 1.1cm, 1.1cm, 1.1cm, 0.9cm),
  align: (left, right, right, right, right, right, right, right, right, right, right),
  header: ([Subdiretório], [Arq.], [Tot.], [Aprox.], [Lim.], [Exata], [Exc.], [Estr.], [B.Num.], [B.Ger.], [Mock]),
  ([`algorithms`], [15], [144], [18], [14], [36], [34], [16], [6], [20], [0]),
  ([`optimizers`], [12], [133], [13], [13], [57], [7], [21], [12], [10], [0]),
  ([`datasets`], [4], [131], [14], [4], [73], [15], [11], [4], [10], [0]),
  ([`gradients`], [6], [101], [62], [1], [16], [19], [0], [0], [3], [0]),
  ([`kernels`], [6], [79], [7], [4], [40], [23], [0], [0], [5], [0]),
  ([`utils`], [11], [68], [4], [0], [27], [17], [12], [1], [5], [2]),
  ([`neural_networks`], [5], [67], [18], [2], [24], [3], [8], [0], [12], [0]),
  ([`circuit`], [3], [24], [0], [1], [18], [4], [0], [0], [1], [0]),
  ([`primitives`], [3], [21], [11], [0], [6], [0], [1], [0], [3], [0]),
  ([`state_fidelities`], [2], [16], [14], [0], [0], [2], [0], [0], [0], [0]),
  ([`connectors`], [8], [15], [5], [0], [2], [2], [0], [0], [6], [0]),
  ([`(root)`], [5], [4], [0], [1], [0], [3], [0], [0], [0], [0]),
  ([*Total*], [*80*], [*803*], [*166*], [*40*], [*299*], [*129*], [*69*], [*23*], [*75*], [*2*]),
)

Nota-se um contraste nítido entre os módulos que formam a base numérica e aqueles voltados a contratos ou integração ponta a ponta:
- Nos módulos unitários numéricos, como `state_fidelities/` (14 de 16 asserções, ou 87,5%), `gradients/` (62 de 101, ou 61,4%) e `primitives/` (11 de 21, ou 52,4%), predominam verificações aproximadas de ponto flutuante sobre sobreposição de estados, derivadas analíticas e valores esperados de Pauli.
- Em contraste, `circuit/` concentra 75,0% das suas 24 asserções em igualdade exata (e 0% em aproximadas), pois valida apenas metadados de construção (número de _qubits_ e contagem de parâmetros) sem simular circuitos.
- Nos módulos de integração de componentes (`neural_networks/`, `kernels/` e `connectors/`), misturam-se verificações estruturais de dimensões de tensores (`shape`, `None` quando não há gradientes de entrada) com comparações aproximadas de passagens _forward_/_backward_ e matrizes de _kernel_.
- Já na camada de sistema (`algorithms/`), apenas 18 de 144 asserções (12,5%) são comparações aproximadas diretas, enquanto aumentam as checagens de limiar (14 de 40 do repositório) e de contrato/exceção (34), substituindo oráculos analíticos por métricas globais de aprendizado de máquina.

== Regimes de Execução, Sementes e Indicadores Estatísticos

O levantamento automatizado dos 30 padrões de execução e análise estatística nos 80 arquivos revela como o repositório controla a estocasticidade quântica. Conforme apresentado na Tabela 4, a abordagem dominante apoia-se em primitivas determinísticas e no travamento de sementes pseudoaleatórias, ao passo que recursos de amostragem, ruído e validação estatística formal são raros ou inexistentes.

#ppgsi.table(
  caption: [Presença de indicadores de execução quântica e validação estatística nos 80 arquivos de teste],
  source: ppgsi.myself,
  columns: (6.5cm, 2.5cm, 2.5cm, 3cm),
  align: (left, right, right, left),
  header: ([Indicador / @api analisada], [Arquivos], [% de 80], [Papel na suíte]),
  ([`algorithm_globals.random_seed`], [37], [46,3%], [Semente global determinística]),
  ([`QuantumCircuit`], [29], [36,3%], [Construção direta de circuitos]),
  ([`seed=`], [16], [20,0%], [Semente em primitivas/otimizadores]),
  ([`QMLSampler`], [14], [17,5%], [Primitiva exata padrão (`shots=None`)]),
  ([`QMLEstimator`], [11], [13,8%], [Primitiva exata padrão (`precision=0`)]),
  ([`Statevector`], [11], [13,8%], [Oráculo exato / análise de estado]),
  ([`transpile` / `generate_preset_pass_manager`], [9 / 8], [11,3% / 10,0%], [Transpilação para _layout_ físico]),
  ([`SparsePauliOp`], [8], [10,0%], [Observáveis de Pauli]),
  ([`GenericBackendV2`], [7], [8,8%], [_Backend_ simulado (sem ruído)]),
  ([`default_shots` / `shots=`], [4 / 3], [5,0% / 3,8%], [Execução com amostragem finita]),
  ([`StatevectorSampler` / `StatevectorEstimator`], [2 / 1], [2,5% / 1,3%], [Primitivas de referência do Qiskit]),
  ([`AerSimulator` / `BasicSimulator` / `NoiseModel`], [0], [0,0%], [Ausência de modelos de ruído]),
  ([`chisquare` / `kstest` / `scipy.stats` / `tvd` / `hellinger` / `kl_div`], [0], [0,0%], [Ausência de testes estatísticos formais]),
)

A inspeção direta das primitivas internas em `qiskit_machine_learning/primitives/sampler.py` e `estimator.py` esclarece o achado arquitetural central do repositório. As classes `QMLSampler` e `QMLEstimator` encapsulam `StatevectorSampler` e `StatevectorEstimator` do Qiskit Core, mas configuram por padrão o *modo analítico exato* (`shots=None` no `QMLSampler` e `default_precision=0.0` no `QMLEstimator`). Nesse modo, nenhum disparo estocástico é sorteado: o simulador calcula diretamente as probabilidades exatas $|alpha_x|^2$ e os valores esperados exatos $chevron.l psi | O | psi chevron.r$ com desvio padrão nulo (`stds == 0.0`). Apenas um subconjunto reduzido -- composto por 7 arquivos que instanciam `GenericBackendV2` (sempre com `noise_info=False` e `seed=123`) e por testes pontuais com `shots=10` ou `shots=256` -- exercita amostragem finita, ainda assim sob semente fixa.

= Discussão Crítica e Adequação das Estratégias de Teste

== Asserções Exatas, Tolerâncias Numéricas e Defeitos Identificados

Embora a natureza estocástica dos algoritmos quânticos torne a igualdade exata inadequada para medições finitas, seu uso nos 299 pontos mapeados (37,2%) mostra-se coerente quando aplicado a contratos estruturais (`num_qubits`, formas de saída, mensagens de erro) ou ao modo analítico exato de `QMLEstimator` (`atol=0.0, rtol=0.0` em `test/primitives/test_estimator.py`) e `QMLSampler` (`counts == {"0": 1, "1": 1}` em `test/primitives/test_sampler.py`). Entretanto, em testes de paridade com amostragem -- como `test_sampling_mode_delegates_to_statevector_sampler` (`QMLSampler(shots=256, seed=123)` contra `StatevectorSampler(default_shots=256, seed=123)`) -- a exigência de igualdade exata nos contadores de bits acopla o teste à implementação interna do gerador de números pseudoaleatórios, em vez de validar a distribuição probabilística resultante.

Quando a suíte recorre a asserções de intervalo numérico (166 chamadas aproximadas diretas e cerca de 14 comparações `allclose`/`isclose` dentro de `assertTrue`), observa-se um espectro de tolerâncias que varia em 15 ordens de grandeza, conforme resume a Tabela 5.

#ppgsi.table(
  caption: [Espectro de tolerâncias numéricas observadas na suíte de testes],
  source: ppgsi.myself,
  columns: (3.2cm, 4.3cm, 3.3cm, 3.7cm),
  align: (left, left, left, left),
  header: ([Faixa de tolerância], [Arquivos representativos], [Regime de execução], [Alvo da verificação]),
  ([`atol=0.0` a `1e-12`], [`test_estimator.py`, `test_compute_uncompute.py`, `test_sampler.py`], [Modo exato (`shots=None` / `precision=0`)], [Valores esperados, fidelidades analíticas e probabilidades]),
  ([`rtol=1e-4, atol=1e-10`], [`test_fidelity_statevector_kernel.py`, `test_fidelity_qkernel.py`], [Modo exato com matrizes fixas], [Matrizes de _kernel_ quântico pré-computadas]),
  ([`places=3`..`6`, `atol=0.01`], [`test_estimator_gradient.py`, `test_sampler_qnn.py`, `optimizers/`], [Modo exato / otimização clássica], [Gradientes analíticos, diferenças finitas (`eps=1e-2`) e mínimos]),
  ([`atol=0.04` a `0.08`], [`test_qbayesian.py`], [Amostragem / rejeição], [Distribuições posteriores de rede bayesiana quântica]),
  ([`atol=0.1` / `places=1`], [`test_estimator_gradient.py`, `test_sampler_qnn.py`], [`GenericBackendV2` com _shots_], [Gradientes amostrados e soma de probabilidades $approx 1$]),
  ([`atol=0.3, rtol=0.3` / `delta=0.1`], [`TestEstimatorQNNV2` (`test_estimator_qnn.py`)], [`GenericBackendV2` (`default_shots=1e3`, `seed=123`)], [Passagens _forward_/_backward_ e ordem de parâmetros]),
)

Uma análise crítica dessas tolerâncias revela três vulnerabilidades práticas importantes para a qualidade da suíte:

+ *Desconexão entre tolerância e erro estatístico de amostragem:* Em nenhuma das ocorrências de `GenericBackendV2` a tolerância é justificada a partir do número de _shots_ $N$. Para $N = 1000$ e um observável limitado por $\|O\| \le 2$, o erro padrão máximo da média amostral é $approx 2 \/ sqrt(1000) approx 0,063$. Contudo, `TestEstimatorQNNV2` adota `atol=0.3, rtol=0.3`, uma margem próxima de $5 sigma$ acrescida de 30% relativos, suficientemente ampla para ocultar desvios sistemáticos reais.
+ *Uso incorreto de parâmetro posicional no NumPy:* O analisador `src/analyze_tests.py` flagrou uma falha concreta na linha 175 do arquivo `test/neural_networks/test_effective_dimension.py`, reproduzida no Código 2. A assinatura `np.testing.assert_array_almost_equal(actual, desired, decimal=6)` recebe como terceiro argumento posicional o número inteiro de casas decimais `decimal` (cuja tolerância efetiva é $1,5 times 10^(-"decimal")$). Ao passar `0.2` na terceira posição pensando tratar-se de tolerância absoluta, o teste permite erros de até $1,5 times 10^(-0,2) approx 0,9464$ -- quase cinco vezes maior do que o pretendido.
+ *Tolerância maior que o defeito de regressão:* Em `test/neural_networks/test_estimator_qnn.py` (linhas 551--553), o método `test_binding_order` verifica se entradas e pesos são vinculados na ordem correta. Conforme exibido no Código 3, o comentário do próprio desenvolvedor registra que o comportamento defeituoso produzia `0.00613403` em vez de `0.00040017` -- uma diferença absoluta de apenas `0.00573`. Entretanto, a asserção utiliza `delta=0.1`, tolerância cerca de 17 vezes maior do que o desvio causado pelo erro, tornando o teste incapaz de detectar a regressão que se propõe a evitar.

#ppgsi.code(
  caption: [Uso indevido do argumento posicional `decimal` em `test_effective_dimension.py` (linha 175)],
  source: ppgsi.myself,
)[```python
effdim1 = global_ed1.get_effective_dimension(self.n_list)
effdim2 = global_ed2.get_effective_dimension(self.n_list)

np.testing.assert_array_almost_equal(effdim1, effdim2, 0.2)
```]

#ppgsi.code(
  caption: [Tolerância `delta=0.1` superior ao erro documentado no comentário em `test_estimator_qnn.py` (linhas 551--553)],
  source: ppgsi.myself,
)[```python
# When parameters were used in circuit order, before being assigned correctly, so inputs
# went to input params, weights to weight params, this gave 0.00613403
self.assertAlmostEqual(res[0][0], 0.00040017, delta=0.1)
```]

== Validação de Fenômenos Quânticos e Lacunas Estatísticas

Quanto à cobertura dos três fenômenos centrais investigados nesta pesquisa -- sobreposição, entrelaçamento e estocasticidade -- o estudo de caso revela um quadro heterogêneo:

- *Sobreposição:* É validada com clareza em nível unitário, sobretudo pela distribuição uniforme `{"0": 0.5, "1": 0.5}` e pelo valor esperado $chevron.l Z chevron.r = 0$ do estado $H|0 chevron.r$ em `test_sampler.py` e `test_estimator.py`.
- *Entrelaçamento:* Apresenta dois níveis de rigor contrastantes. Em `test_sampler.py`, o teste do circuito de Bell (`H` seguido de `CX`) compara apenas as probabilidades conjuntas na base computacional com o `Statevector` de referência; conforme discutido no Capítulo 2, essa checagem isolada não distingue $|Phi^+ chevron.r$ de uma mistura clássica incoerente. Em contrapartida, `test/datasets/test_entanglement_concentration.py` implementa uma validação fisicamente sólida: calcula a métrica de _Concentratable Entanglement_ sobre o objeto `Statevector` utilizando traço parcial (`partial_trace`) e pureza das matrizes densidade reduzidas para todos os subconjuntos não vazios de _qubits_, confirmando que as classes `"easy"` e `"hard"` possuem graus distintos de emaranhamento dentro de $\pm 0,02$.
- *Estocasticidade e ruído:* Constitui a principal lacuna da suíte. Em todos os 80 arquivos, *não há um único teste estatístico formal* (como teste $chi^2$ de aderência, Kolmogorov-Smirnov, distância de variação total ou divergência de Kullback-Leibler) recomendado pela literatura para validação estocástica #ppgsi.cite("huang2019statistical", "ali2021assessing"). Mesmo quando `shots=10` é configurado em `test_fidelity_statevector_kernel.py`, o teste trava `algorithm_globals.random_seed = 10598` e compara a matriz contra valores fixos de uma única realização pseudoaleatória, sem avaliar variância ou distribuição em múltiplas rodadas. Da mesma forma, *0 de 80 arquivos* utilizam `NoiseModel` ou `AerSimulator` com ruído realístico, limitando a verificação da resiliência dos algoritmos em cenários @nisq.

Os testes diferenciais -- confrontando `QMLSampler` com `StatevectorSampler`, circuito manual com `qnn_circuit`, `SamplerQNN` com `EstimatorQNN` em `test_effective_dimension.py` e gradientes analíticos com diferenças finitas centrais (`eps=1e-2`) em `test_sampler_qnn.py` -- são muito eficazes para prevenir regressões de refatoração, mas compartilham componentes do mesmo ecossistema Qiskit e, portanto, não atuam como oráculos físicos independentes.

== Testes de Integração, Exemplares de Boas Práticas e Matriz de Adequação

Nos testes de integração ponta a ponta do diretório `algorithms/` (como `test_vqc.py`, `test_vqr.py` e `test_neural_network_classifier.py`), a mudança para limiares de acurácia (`self.assertGreater(score, 0.5)`) evita instabilidades de convergência em @cobyla ou @spsa, porém gera oráculos excessivamente permissivos. Em `test_vqc.py`, por exemplo, os conjuntos binários sintéticos contêm apenas 6 amostras (`n_samples=6`) com separação linear acentuada (`class_sep=5.0`). Exigir `score > 0.5` sobre 6 amostras facilmente separáveis equivale a superar o acaso por apenas uma amostra, verificando que o fluxo executa sem erros de @api, mas não garantindo qualidade preditiva ou eficácia do circuito variacional.

Por outro lado, a suíte contém exemplares notáveis de testes baseados em invariantes e propriedades físicas, como a verificação de matriz semidefinida positiva (@psd) sob ruído injetado em `test_fidelity_statevector_kernel.py` (garantindo autovalores $\ge -10^(-10)$ com `enforce_psd=True`) e o teste de regressão de marginalização após transpilação em `test/neural_networks/test_sampler_qnn.py`, reproduzido parcialmente no Código 4. Nesse caso, o teste força deliberadamente os 2 _qubits_ lógicos de um estado de Bell para posições físicas altas (`[5, 7]`) em um _backend_ de 8 _qubits_ e usa `SamplerV2` (evitando `QMLSampler`, que mascararia o problema), assegurando que a dimensão de saída permaneça $2^2 = 4$ e que a massa de probabilidade continue somando aproximadamente $1,0$.

#ppgsi.code(
  caption: [Teste de regressão de _layout_ após transpilação em `test_sampler_qnn.py` (linhas 472--541)],
  source: ppgsi.myself,
)[```python
pm = generate_preset_pass_manager(
    optimization_level=1, backend=self.backend, initial_layout=[5, 7]
)
transpiled = pm.run(qc)
qnn = SamplerQNN(circuit=transpiled, sampler=SamplerV2(mode=self.backend))
self.assertEqual(qnn.num_virtual_qubits, 2)
result = qnn.forward(input_data=None, weights=None)
self.assertEqual(result.shape[1], 4)
self.assertAlmostEqual(float(np.sum(result[0])), 1.0, places=1)
```]

O Quadro 2 consolida a avaliação crítica de todas as sete estratégias identificadas na suíte do Qiskit Machine Learning, relacionando sua presença empírica, os fenômenos cobertos e sua adequação geral para software quântico.

#ppgsi.frame(
  caption: [Matriz de adequação das estratégias de teste observadas no Qiskit Machine Learning],
  source: ppgsi.myself,
  columns: (2.8cm, 2.3cm, 3.1cm, 3.5cm, 2.8cm),
  align: left,
  header: ([Estratégia], [Presença], [Fenômenos cobertos], [Principais limitações], [Adequação]),
  ([Igualdade exata], [37,2% (299)], [Contratos e modo analítico exato], [Quebra sob _shots_ sem semente; acoplamento ao PRNG], [Alta para estrutura; baixa para estocástico]),
  ([Tolerância numérica], [20,7% (166) + ~14], [Expectativas, fidelidades, gradientes], [Tolerâncias _ad hoc_ (`0.3`, `delta=0.1`); erro em `decimal=0.2`], [Média-alta se derivada de $N$]),
  ([Limiares (`> 0.5`)], [5,0% (40)], [Convergência de treino em @qml], [Valida apenas execução sem erro em dados triviais], [Baixa-média (oráculo fraco)]),
  ([Estado exato + semente], [37 arq. com semente], [Sobreposição e interferência ideais], [Evita testar variância finita e ruído @nisq], [Alta em unitários; insuficiente só]),
  ([Teste diferencial], [~10 arquivos], [Consistência entre primitivas e gradientes], [Viés de ecossistema compartilhado], [Alta para integração e refatoração]),
  ([Invariantes quânticos], [~15 checagens], [Normalização, @psd, emaranhamento, _layout_], [Subutilizada; Bell limitado à base $Z$], [Muito alta (deve ser expandida)]),
  ([Testes estatísticos], [0,0% (0/80)], [Distribuições completas sob _shots_], [Totalmente ausente na suíte analisada], [Essencial (lacuna crítica)]),
)

= Diretrizes Propostas para Testes de Programas Quânticos

Com base nas evidências empíricas obtidas no Qiskit Machine Learning e nas recomendações da literatura de Engenharia de Software Quântico #ppgsi.cite("huang2019statistical", "honarvar2020property", "ali2021assessing", "fortunato2022qmutpy"), propõem-se sete diretrizes práticas para orientar desenvolvedores na construção de suítes de teste mais confiáveis:

+ *Separar explicitamente testes determinísticos exatos de testes estocásticos por amostragem:* Utilizar simuladores analíticos exatos (como `QMLSampler(shots=None)` e `QMLEstimator(default_precision=0.0)`) para testes unitários rápidos de lógica de circuito, formas de tensores e contratos de @api, reservando uma camada explícita para validar o comportamento sob amostragem finita sem misturar regimes de execução.
+ *Derivar tolerâncias numéricas a partir do número de _shots_ $N$ e explicitar palavras-chave:* Substituir constantes arbitrárias (como `atol=0.3` ou `delta=0.1`) por limites fundamentados no erro padrão $cal(O)(1 \/ sqrt(N))$ ou em desigualdades probabilísticas (como Hoeffding). Sempre passar `atol` e `rtol` nominalmente em `np.testing.assert_allclose`, evitando passar valores decimais posicionais a `assert_array_almost_equal`.
+ *Adotar testes de hipóteses estatísticas e métricas de distribuição:* Complementar verificações pontuais com testes de aderência $chi^2$, distância de variação total ou distância de Hellinger ao comparar histogramas de contagens obtidos com _shots_ finitos frente a distribuições teóricas de referência.
+ *Validar entrelaçamento e coerência além de uma única base de medição:* Evitar validar circuitos emaranhados apenas pelas probabilidades na base computacional $Z$. Incluir medições em bases complementares (como $X$ e $Z$), desigualdades de Bell ou métricas baseadas em traço parcial e pureza em testes com simulador de estado.
+ *Fortalecer oráculos de integração em QML além de `score > 0.5`:* Combinar verificações finais de acurácia em @vqc, @vqr ou @svm quântico com invariantes de treinamento -- como redução monotônica ou consistente da função de custo e superação clara de classificadores aleatórios de base -- sobre conjuntos de dados suficientemente informativos.
+ *Incorporar testes controlados com modelos de ruído:* Manter ao menos um conjunto enxuto de testes com ruído de leitura e despolarização (por exemplo, habilitando `noise_info=True` em `GenericBackendV2` ou `NoiseModel` do Qiskit Aer) para exercitar caminhos de correção como `enforce_psd=True` e marginalização de _qubits_ auxiliares ruidosos.
+ *Preservar testes de invariância de transpilação e documentar a proveniência de oráculos:* Replicar o padrão de `test_postprocess_with_transpiled_layout` sempre que componentes consumam circuitos transpilados para topologias físicas maiores, além de documentar nos _docstrings_ como valores de referência numéricos pré-calculados (`CASE_DATA`) foram obtidos.

O Quadro 3 sintetiza as sete diretrizes propostas, relacionando cada recomendação ao problema específico que ela mitiga no desenvolvimento de software quântico.

#ppgsi.frame(
  caption: [Síntese das sete diretrizes propostas para testes de software quântico],
  source: ppgsi.myself,
  columns: (1.2cm, 4.3cm, 4.5cm, 4.5cm),
  align: (center, left, left, left),
  header: ([ID], [Diretriz], [Problema mitigado], [Prática recomendada]),
  ([D1], [Separação exato vs. amostrado], [Confusão entre testes de contrato e testes estocásticos], [Rotular regimes em `QMLSampler`/`QMLEstimator` e suítes com _shots_]),
  ([D2], [Tolerâncias derivadas de $N$], [Margens _ad hoc_ (`0.3`, `delta=0.1`) e erro `decimal=0.2`], [Calcular limites via $1\/sqrt(N)$ e usar `assert_allclose(atol=..., rtol=...)`]),
  ([D3], [Testes estatísticos formais], [Ausência total de validação de distribuições (0/80)], [Aplicar $chi^2$, TVD ou distância de Hellinger em saídas amostradas]),
  ([D4], [Verificação multibase de entrelaçamento], [Falso positivo de misturas clássicas na base $Z$], [Medir em bases $X$/$Z$ ou avaliar pureza via `partial_trace`]),
  ([D5], [Oráculos robustos em QML], [Limiares fracos (`score > 0.5`) em 6 amostras], [Verificar queda da função de perda e comparação contra _baseline_]),
  ([D6], [Testes com modelos de ruído], [Ausência de simulação @nisq (0/80 arquivos)], [Exercitar `NoiseModel` / `noise_info=True` em testes de resiliência]),
  ([D7], [Invariância de _layout_ e rastreabilidade], [_Bugs_ de mapeamento físico e constantes opacas], [Forçar `initial_layout` alto na transpilação e documentar oráculos]),
)

= Conclusão

Este trabalho investigou como o _framework_ Qiskit Machine Learning testa programas híbridos clássico-quânticos por meio de análise estática baseada em @ast. A construção do analisador `src/analyze_tests.py` superou as limitações dos protótipos iniciais e permitiu mapear integralmente os 80 arquivos Python da suíte, extraindo 803 asserções distribuídas entre testes unitários, de integração de componentes e de sistema.

Os resultados respondem diretamente ao problema de pesquisa: embora os desenvolvedores combinem verificações estruturais, oráculos numéricos aproximados, testes diferenciais e invariantes quânticos expressivos (como _Concentratable Entanglement_, propriedades @psd e marginalização após transpilação), a suíte evita, em grande parte, testar a natureza estocástica dos algoritmos quânticos. O emprego padrão de `QMLSampler` e `QMLEstimator` em modo analítico exato e o travamento de sementes em quase metade dos arquivos garantem rapidez e determinismo em integração contínua, mas deixam descobertas a validação estatística de distribuições (0/80 arquivos) e a simulação sob modelos de ruído (0/80 arquivos). Ademais, o estudo revelou defeitos concretos oriundos de tolerâncias _ad hoc_, como `delta=0.1` mascarando um erro documentado de `0.00573` e a passagem de `0.2` ao argumento posicional `decimal` do NumPy.

Como principais limitações deste estudo, destacam-se o caráter exclusivamente estático da análise -- que não executou dinamicamente a suíte nem mediu sua eficácia por injeção de faltas -- e o recorte temporal em um único _commit_ (`3bdcce7`) de um único _framework_. Como trabalhos futuros, propõe-se: (i) aplicar análise de mutação quântica com ferramentas como QMutPy #ppgsi.cite("fortunato2022qmutpy") para mensurar empiricamente quantos mutantes sobrevivem às tolerâncias frouxas e aos limiares `score > 0.5`; (ii) estender o analisador @ast a outros _frameworks_ como PennyLane e Cirq para comparação interplataformas; e (iii) converter as sete diretrizes propostas em regras automatizadas de _linter_ para verificação contínua de suítes quânticas.

_Nota sobre o uso de Inteligência Artificial:_ Em consonância com a transparência declarada no plano de atividades, ferramentas de Inteligência Artificial generativa foram empregadas como apoio na organização estrutural do analisador estático, na revisão textual e na verificação sintática de código Typst; toda a coleta de dados no repositório, a interpretação científica e a validação final dos resultados são de responsabilidade integral do autor.

#ppgsi.references()
