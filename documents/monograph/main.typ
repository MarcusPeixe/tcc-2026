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
      body: [A computação quântica funciona de forma bem diferente da computação clássica. Ela se baseia em fenômenos como sobreposição, entrelaçamento entre _qubits_ e medições aleatórias, o que exige novas formas de testar software. Este trabalho analisa como o _framework_ Qiskit Machine Learning testa programas híbridos clássico-quânticos. Para isso, foi desenvolvido um analisador estático em Python usando o módulo nativo `ast` (_Abstract Syntax Tree_). A análise cobriu todos os 80 arquivos de teste do repositório e classificou 803 asserções entre testes unitários, de integração de componentes e de sistema, observando também o modo de execução, as tolerâncias numéricas e os fenômenos quânticos cobertos. Os resultados mostram que a maior parte dos testes roda em modo determinístico exato (37,2% das asserções usam igualdade exata, contra 20,7% que usam tolerância numérica), sem nenhum teste de hipótese estatística e sem simulação com ruído. Além disso, muitas tolerâncias numéricas são escolhidas sem justificativa estatística, chegando a esconder erros reais ou usar incorretamente parâmetros do NumPy. Ao final, são propostas sete diretrizes práticas para ajudar desenvolvedores a escrever testes mais confiáveis para programas quânticos.],
      keywords: ("Computação Quântica", "Teste de Software", "Qiskit Machine Learning", "Análise Estática", "AST"),
    ),
    en-us: (
      body: [Quantum computing works very differently from classical computing. It relies on superposition, qubit entanglement, and random measurements, which require new ways to test software. This work investigates how the Qiskit Machine Learning framework tests hybrid classical-quantum programs using a Python static analyzer built with the native `ast` (Abstract Syntax Tree) module. The analysis covers all 80 test files in the repository and classifies 803 assertions across unit, component-integration, and system-integration tests, while checking execution modes, numerical tolerances, and covered quantum phenomena. The results show that most tests run in an exact deterministic mode (37.2% exact equality assertions versus 20.7% approximate numeric checks), with zero statistical hypothesis tests and zero noise simulation. In addition, many numerical tolerances are chosen ad hoc, sometimes masking real bugs or misusing NumPy positional arguments. Finally, seven practical guidelines are proposed to help developers write more reliable tests for quantum software.],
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
  list-algorithms: false,
  symbols: (
    ([$|psi chevron.r$], [Vetor de estado quântico]),
    ([$|Phi^+ chevron.r$], [Estado de Bell maximamente emaranhado ($1\/sqrt(2)(|00 chevron.r + |11 chevron.r)$)]),
    ([$N$], [Número de execuções (_shots_) de um circuito quântico]),
    ([$chi^2$], [Estatística qui-quadrado para testes de aderência]),
    ([$cal(O)$], [Notação de ordem de crescimento]),
    ([$sigma$], [Desvio padrão amostral]),
  ),
)

#show table.cell: set par(leading: 0.55em, justify: false)
#show table.cell: set text(size: 10pt)
#set table(fill: (_, y) => if y > 0 and calc.odd(y) { luma(246) })

= Introdução

A computação clássica sustenta grande parte da tecnologia atual, mas encontra limites em problemas cujo custo de processamento cresce rápido demais conforme o tamanho da entrada aumenta. Nesse contexto, a computação quântica surge como uma alternativa capaz de usar propriedades da mecânica quântica -- como a sobreposição de estados, o entrelaçamento entre _qubits_ e a interferência -- para lidar com problemas difíceis para computadores comuns #ppgsi.cite("murillo2024"). Uma das aplicações mais estudadas nessa área é o @qml, que junta circuitos quânticos ajustáveis com técnicas clássicas de otimização e aprendizado #ppgsi.cite("biamonte2017quantum", "schuld2021machine").

Embora ferramentas como o Qiskit já sejam amplamente usadas, as boas práticas de Engenharia de Software para sistemas quânticos ainda estão em formação #ppgsi.cite("miranskyy2019software"). No teste de software clássico, normalmente basta executar uma função determinística e comparar o retorno com o valor esperado usando igualdade exata. Em programas quânticos, isso não funciona da mesma maneira: ao medir um circuito, a sobreposição é destruída e o resultado sai como uma sequência binária aleatória. Quando o circuito é executado várias vezes com um número finito de medições (_shots_), os resultados oscilam em torno de uma média ou distribuição esperada #ppgsi.cite("huang2019statistical"). Por isso, testar algoritmos quânticos exige comparações aproximadas por faixa de tolerância, testes estatísticos ou checagem de propriedades matemáticas.

Este trabalho analisa na prática como os desenvolvedores de um _framework_ real lidam com esses desafios. O estudo de caso foi feito no repositório Qiskit Machine Learning #ppgsi.cite("qiskit_ml"), criado no ecossistema da IBM Quantum e mantido pela comunidade Qiskit. A pesquisa foi desenvolvida na @each da @usp, seguindo as normas da @abnt adotadas pelo curso de Sistemas de Informação.

O objetivo geral do trabalho é entender como o Qiskit Machine Learning testa seu próprio código, verificando se e como as técnicas utilizadas avaliam aspectos quânticos como sobreposição, entrelaçamento e estocasticidade em testes unitários e de integração. Os objetivos específicos são:

+ Construir um analisador estático em Python usando o módulo nativo `ast` #ppgsi.cite("python_ast") para localizar e registrar automaticamente as estruturas de teste, asserções, tolerâncias e configurações de execução.
+ Extrair de forma automática todos os testes da suíte do Qiskit Machine Learning.
+ Classificar e examinar os testes extraídos, separando testes unitários e de integração e observando como o modo de execução (exato ou por amostragem) afeta a forma de validar os resultados.
+ Avaliar criticamente se as técnicas encontradas são adequadas para código quântico e propor diretrizes práticas para desenvolvedores.

Os capítulos seguintes estão organizados assim: o Capítulo 2 explica os conceitos básicos de computação quântica, @qml, testes quânticos e análise estática via @ast; o Capítulo 3 mostra a metodologia e a construção do analisador estático; o Capítulo 4 traz os números e padrões encontrados nos 80 arquivos de teste; o Capítulo 5 analisa os pontos fortes, as limitações e os erros reais achados nos testes; o Capítulo 6 reúne sete diretrizes práticas; e o Capítulo 7 apresenta as conclusões.

= Fundamentação Teórica

== Computação Quântica e Aprendizado de Máquina Quântico

Enquanto um bit clássico vale sempre $0$ ou $1$, o _qubit_ pode estar em uma combinação dos dois estados ao mesmo tempo, chamada de sobreposição #ppgsi.cite("schuld2021machine"). Em notação matemática, o estado $|psi chevron.r$ de um _qubit_ é escrito como:

$ |psi chevron.r = alpha |0 chevron.r + beta |1 chevron.r, quad "onde" alpha, beta in CC "e" |alpha|^2 + |beta|^2 = 1 $

Quando trabalhamos com $n$ _qubits_, o sistema passa a representar $2^n$ combinações simultaneamente. Ao aplicar portas lógicas quânticas sobre vários _qubits_ -- como uma porta Hadamard ($H$) seguida de uma porta controlada `CNOT` (`CX`) -- podemos criar um estado emaranhado, como o estado de Bell $|Phi^+ chevron.r$:

$ |Phi^+ chevron.r = 1 / sqrt(2) (|00 chevron.r + |11 chevron.r) $

Nesse estado, os dois _qubits_ ficam ligados: ao medir o primeiro e obter $0$, o segundo também dará $0$; se o primeiro der $1$, o segundo também dará $1$. Quando medimos um circuito na base computacional, o estado deixa de ser uma sobreposição e colapsa para uma cadeia de bits $x in {0, 1}^n$ com probabilidade $P(x) = |alpha_x|^2$. Em máquinas quânticas reais ou em simuladores com amostragem, é preciso rodar o circuito $N$ vezes (_shots_) para estimar as probabilidades $hat(p)_x = c_x \/ N$ ou o valor esperado de um observável $O$, dado por $chevron.l psi | O | psi chevron.r$ #ppgsi.cite("huang2019statistical").

No @qml, modelos híbridos juntam duas partes: um circuito quântico com parâmetros ajustáveis e um otimizador clássico que ajusta esses parâmetros #ppgsi.cite("biamonte2017quantum", "schuld2021machine"). No Qiskit Machine Learning #ppgsi.cite("qiskit_ml"), essa ideia aparece em redes neurais quânticas (@qnn, nas classes `EstimatorQNN` e `SamplerQNN`), em _kernels_ quânticos baseados em fidelidade (`FidelityQuantumKernel` e `FidelityStatevectorKernel`) e em classificadores e regressores completos, como @vqc, @vqr e @qsvc, integrados ao _scikit-learn_ e ao PyTorch.

== Desafios do Teste de Software Quântico

Testar programas quânticos é mais difícil do que testar programas clássicos por seis razões principais apontadas pela literatura #ppgsi.cite("miranskyy2019software", "murillo2024"):

- *Impossibilidade de inspecionar sem alterar:* Não é possível copiar um estado quântico desconhecido para debugar o programa no meio da execução, e qualquer medição destrói a sobreposição. Em hardware real, isso impede usar asserções tradicionais no meio do circuito #ppgsi.cite("huang2019statistical").
- *Resultados aleatórios e erro de amostragem:* Com um número finito $N$ de _shots_, o resultado medido varia em torno do valor teórico, com erro padrão proporcional a $cal(O)(1 \/ sqrt(N))$. Por isso, verificar igualdade exata (`resultado == esperado`) quase sempre falha em execuções reais. Os testes precisam aceitar uma margem de erro ou usar testes estatísticos para comparar distribuições #ppgsi.cite("ali2021assessing", "wang2021quito").
- *Limitação de medir apenas em uma base:* Conferir só as probabilidades na base padrão ($Z$) nem sempre prova que existe entrelaçamento. O estado emaranhado $|Phi^+ chevron.r$ gera $50\%$ de `00` e $50\%$ de `11` na base $Z$. Porém, uma mistura clássica comum $rho_"mix" = 1\/2 |00 chevron.r chevron.l 00| + 1\/2 |11 chevron.r chevron.l 11|$ produz exatamente os mesmos números na base $Z$, mesmo sem ter entrelaçamento nenhum. Para ter certeza de que há entrelaçamento, é preciso medir em outras bases ou inspecionar a matriz densidade do simulador.
- *Dificuldade de calcular o resultado esperado (problema do oráculo):* Simular um circuito quântico em um computador clássico exige recursos que crescem exponencialmente com o número de _qubits_, na ordem de $cal(O)(2^n)$ #ppgsi.cite("murillo2024"). Como não dá para simular circuitos grandes facilmente, os testes costumam usar circuitos pequenos resolvidos à mão, simuladores de vetor de estado, comparação entre duas implementações ou propriedades matemáticas simples #ppgsi.cite("honarvar2020property").
- *Ruído físico e transpilação:* Computadores quânticos atuais (@nisq) sofrem com erros nas portas e na leitura dos _qubits_. Além disso, antes de rodar o circuito, o compilador (transpilador) reorganiza os _qubits_ lógicos em _qubits_ físicos e adiciona _qubits_ extras. Se o código de pós-processamento não filtrar esses _qubits_ corretamente, surgem erros difíceis de perceber #ppgsi.cite("paltenghi2022bugs").
- *Camadas mistas no QML:* Em algoritmos híbridos, a aleatoriedade não vem só das medições quânticas. Ela também vem da geração de dados, dos pesos iniciais, dos otimizadores clássicos (como @cobyla e @spsa) e do cálculo aproximado de gradientes.

Trabalhos recentes reforçam esses cuidados. #ppgsi.prose("paltenghi2022bugs") estudaram defeitos reais em plataformas como o Qiskit e encontraram vários erros ligados à ordem de _qubits_, portas lógicas e integração clássico-quântica. Já #ppgsi.prose("fortunato2022qmutpy") criaram a ferramenta de mutação QMutPy para Qiskit e mostraram que testes com tolerâncias muito largas deixam passar bugs reais no circuito. Isso motivou métodos baseados em cobertura de saída probabilística #ppgsi.cite("ali2021assessing", "wang2021quito") e verificação de propriedades #ppgsi.cite("honarvar2020property").

== Análise Estática Baseada em Árvores de Sintaxe Abstrata

A análise estática examina o código-fonte sem precisar executá-lo, usando estruturas parecidas com as do _front-end_ de compiladores #ppgsi.cite("aho2006compilers", "nielson2015principles"). No Python, a biblioteca padrão `ast` lê o arquivo `.py` e transforma o texto em uma árvore de nós tipados (`ClassDef`, `FunctionDef`, `Call`, `Assert`), chamada de @ast #ppgsi.cite("python_ast").

Percorrer essa árvore com a classe `ast.NodeVisitor` é muito mais confiável do que buscar palavras com expressões regulares. O analisador sabe exatamente dentro de qual classe ou função cada asserção está e consegue extrair os argumentos passados para cada chamada. Embora a análise estática não meça quantos testes falham ao rodar o código, ela mostra com precisão todas as técnicas, tolerâncias e configurações usadas em toda a base de testes.

= Metodologia e Desenvolvimento do Analisador Estático

== Caracterização do Estudo de Caso: Qiskit Machine Learning

O estudo foi feito sobre o repositório `qiskit-machine-learning` #ppgsi.cite("qiskit_ml"), na versão correspondente ao _commit_ `3bdcce7` (`0.9.0-23-g3bdcce7`). A pasta `test/` possui 80 arquivos Python espalhados entre a raiz (5 arquivos) e 11 subdiretórios, cobrindo desde blocos básicos (circuitos, primitivas, fidelidades, gradientes, otimizadores, conjuntos de dados e utilitários) até módulos integrados (conectores PyTorch, _kernels_ e redes neurais) e algoritmos completos.

== Evolução do Analisador Estático em Python

No início do projeto, foram criados dois scripts simples usando `ast`: `src/get-all-tests.py` e `src/get-all-asserts.py`. Eles encontravam métodos começando com `test_` e listavam chamadas do tipo `self.assert*` dentro de classes `Test*`. Porém, ao comparar esses scripts com o código real dos testes, apareceram cinco falhas importantes de cobertura.

Essas cinco lacunas foram corrigidas na versão final do analisador:

- *Arquivos na raiz:* a busca inicial pulava os 5 arquivos localizados diretamente na raiz de `test/`, problema corrigido com uma varredura recursiva completa dos 80 arquivos.
- *Asserções externas ao `unittest`:* o protótipo ignorava 155 asserções do NumPy, além de 1 `assert` nativo e 2 checagens de _mock_; o analisador final passa a reconhecer todas pelo nome da chamada.
- *Funções auxiliares:* a leitura restrita a métodos `test_*` deixava de fora 45 asserções escritas em 11 funções auxiliares, que passaram a ser rastreadas por contexto de escopo.
- *Verificações numéricas encapsuladas:* 23 checagens de tolerância escritas dentro de `assertTrue` ou `assertFalse` eram contadas como booleanas comuns e passaram a ser inspecionadas internamente.
- *Contexto de execução e parametrização:* a nova versão também identifica casos parametrizados (@ddt), extrai tolerâncias numéricas e mapeia 30 indicadores ligados a simuladores, sementes e _shots_.

Para resolver esses problemas, foi escrito o analisador completo `src/analyze_tests.py`, usando apenas bibliotecas nativas do Python. A Figura 1 mostra as cinco etapas do programa: leitura dos 80 arquivos, geração da @ast, percurso com `SuiteVisitor` sem contar funções aninhadas duas vezes, classificação das asserções com checagem de tolerâncias e exportação em JSON e Markdown.

#ppgsi.figure(
  ppgsi.cetz.canvas({
    import ppgsi.cetz.draw: *
    let steps = (
      (2.4, [Arquivos `.py` \ (`test/`, $n=80$)], rgb("#e6f0fa")),
      (2.8, [`ast.parse` \ (Árvore Sintática)], rgb("#ececec")),
      (2.5, [`SuiteVisitor` \ (Escopo + @ddt)], rgb("#e8f5e9")),
      (3.2, [Extrator Semântico \ (8 categorias + tol.)], rgb("#fff3e0")),
      (3.0, [Relatórios \ (JSON / Markdown)], rgb("#f3e5f5")),
    )
    let gap = 0.45
    let x = 0.0
    for idx in range(steps.len()) {
      let (w, lbl, fillc) = steps.at(idx)
      rect((x, -0.7), (x + w, 0.7), fill: fillc, stroke: 0.6pt, radius: 0.12)
      content((x + w / 2, 0), align(center, text(size: 8pt, lbl)))
      if idx < steps.len() - 1 {
        line((x + w + 0.05, 0), (x + w + gap - 0.05, 0), mark: (end: ">"), stroke: 0.8pt)
      }
      x += w + gap
    }
  }),
  caption: [Etapas de funcionamento do analisador estático (`src/analyze_tests.py`)],
  source: ppgsi.myself,
)

O Código 1 mostra a função que extrai as tolerâncias numéricas e avisa automaticamente quando encontra um número decimal não inteiro passado por posição para funções como `assert_array_almost_equal`.

#ppgsi.code(
  caption: [Extração de tolerâncias e aviso de uso incorreto de `decimal` em `src/analyze_tests.py`],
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

O repositório não divide os arquivos em pastas chamadas `unit/` e `integration/`, mas a organização das pastas acompanha a arquitetura do sistema em três níveis:

1. *Camada 1 -- Testes unitários* (`circuit/`, `primitives/`, `state_fidelities/`, `gradients/`, `optimizers/`, `datasets/` e `utils/`): testam peças isoladas com circuitos pequenos ou fórmulas fechadas.
2. *Camada 2 -- Integração de componentes* (`kernels/`, `neural_networks/` e `connectors/`): ligam circuitos a transpiladores, gradientes e bibliotecas como PyTorch e _scikit-learn_.
3. *Camada 3 -- Sistema* (`algorithms/` e `test_readme_sample.py`): rodam o fluxo completo de treino, inferência e avaliação em @qml.

Cada asserção extraída foi classificada em uma de oito categorias:
1. `exact_equality`: igualdade exata (`assertEqual`, `assert_array_equal`, `assert_equal`, `assertListEqual`, `assertDictEqual`, `assertNotEqual`);
2. `approximate_numeric`: comparação com faixa de tolerância (`np.testing.assert_allclose`, `assert_allclose`, `self.assertAlmostEqual`, `np.testing.assert_array_almost_equal`, `np.testing.assert_almost_equal`);
3. `exception_warning`: checagem de erros ou avisos (`assertRaises`, `assertWarns`, `fail`);
4. `structural_type_membership`: verificação de tipo, valor nulo, presença em coleção ou padrão de texto (`assertIsInstance`, `assertIsNone`, `assertIsNotNone`, `assertIn`, `assertRegex`);
5. `threshold_inequality`: checagem de limites mínimo ou máximo (`assertGreater`, `assertLess`, `assertGreaterEqual`, `assertLessEqual`);
6. `boolean_numeric_check`: `assertTrue`, `assertFalse` ou `assert` envolvendo expressões numéricas como `np.allclose`, `np.isclose`, `abs(...) < tol` ou comparações de matrizes;
7. `boolean_general`: asserções booleanas sem comparação numérica de tolerância;
8. `mock_or_other`: asserções sobre objetos simulados (`assert_called_once_with`, `assert_not_called`).

O script também procurou 30 termos ligados à execução quântica (`QMLSampler`, `QMLEstimator`, `StatevectorSampler`, `StatevectorEstimator`, `GenericBackendV2`, `AerSimulator`, `NoiseModel`, `shots=`, `default_shots`, `random_seed`, `seed=`, `transpile`, `Statevector`) e a testes estatísticos (`chisquare`, `kstest`, `scipy.stats`, `pvalue`, `kl_div`, `wasserstein`, `hellinger`, `tvd`).

= Resultados da Análise do Repositório

== Visão Quantitativa Geral da Suíte de Testes

A execução de `src/analyze_tests.py` cobriu todos os 80 arquivos em `data/qiskit-machine-learning/test`. Como mostra a Tabela 1, existem 69 classes de teste -- sendo 35 (50,7%) marcadas com `@ddt` para rodar o mesmo teste com vários dados de entrada -- e 407 métodos `test_*` (105 deles parametrizados com `@data` ou `@idata`). Foram encontradas 803 asserções no total: 758 dentro de métodos `test_*` (94,4%) e 45 dentro de 11 funções auxiliares (5,6%).

#ppgsi.table(
  caption: [Números gerais da suíte de testes do Qiskit Machine Learning],
  source: ppgsi.myself,
  columns: (10.5cm, 2.5cm),
  align: (left, right),
  header: ([Métrica], [Quantidade]),
  ([Arquivos `.py` na pasta `test/` (11 subdiretórios + 5 na raiz)], [80]),
  ([Classes de teste (`Test*` / `*TestCase`)], [69]),
  ([Classes decoradas com `@ddt` (50,7%)], [35]),
  ([Métodos de teste (`def test_*`)], [407]),
  ([Métodos parametrizados com `@data` ou `@idata` (25,8%)], [105]),
  ([Funções auxiliares com asserções], [11]),
  ([Asserções dentro de métodos `test_*` (94,4%)], [758]),
  ([Asserções dentro de funções auxiliares (5,6%)], [45]),
  ([Asserções com tolerância explícita], [125]),
  ([*Total de asserções extraídas*], [*803*]),
)

Quando dividimos essas 803 asserções pelas oito categorias, a igualdade exata aparece como a técnica mais usada no repositório. A Tabela 2 mostra quantas vezes cada categoria aparece e as principais funções do `unittest` e do `np.testing` encontradas.

#ppgsi.table(
  caption: [Distribuição das 803 asserções por categoria e função],
  source: ppgsi.myself,
  columns: (3.2cm, 1.3cm, 1.8cm, 1fr),
  align: (left, right, right, left),
  header: ([Categoria], [Total], [Proporção], [Principais funções (ocorrências)]),
  ([Igualdade exata], [299], [37,2%], [`assertEqual` (255), `assert_array_equal` (25), `assertNotEqual` (8), `assert_equal` (5), `assertListEqual` (3), `assertDictEqual` (3)]),
  ([Aproximada numérica], [166], [20,7%], [`assert_allclose` (92), `assertAlmostEqual` (41), `assert_array_almost_equal` (22), `assert_almost_equal` (11)]),
  ([Exceção e aviso], [129], [16,1%], [`assertRaises` (121), `assertWarns` (4), `fail` (4)]),
  ([Booleana geral], [75], [9,3%], [`assertTrue` (58), `assertFalse` (16), `assert` puro (1)]),
  ([Estrutural / tipo], [69], [8,6%], [`assertIsInstance` (22), `assertIsNone` (18), `assertIn` (16), `assertIsNotNone` (12), `assertRegex` (1)]),
  ([Limiar / desigualdade], [40], [5,0%], [`assertGreater` (17), `assertLess` (9), `assertGreaterEqual` (7), `assertLessEqual` (7)]),
  ([Booleana numérica], [23], [2,9%], [`assertTrue`/`False` com `allclose`, `isclose`, `abs(...) < tol` ou vetores]),
  ([_Mock_ / outras], [2], [0,2%], [`assert_called_once_with` (1), `assert_not_called` (1)]),
)

Mesmo juntando as três categorias que lidam com números aproximados ou faixas de valores -- aproximada numérica (166), limiares (40) e booleanas numéricas (23) -- chegamos a apenas 229 asserções (28,5%). A Figura 2 ilustra essa diferença: a suíte ainda usa muito mais checagens clássicas de igualdade exata e exceções do que verificações aproximadas.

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
  caption: [Quantidade de asserções por categoria na suíte analisada],
  source: ppgsi.myself,
)

== Distribuição por Módulo e Camadas de Teste

O tipo de asserção muda bastante dependendo da pasta analisada, acompanhando a passagem dos testes unitários para os de integração. A Tabela 3 mostra os números completos por subdiretório.

#[
  #show table.cell: set text(size: 8.5pt)
  #ppgsi.table(
    caption: [Quantidade de arquivos e categorias de asserção por subdiretório de `test/`],
    source: ppgsi.myself,
    columns: (auto, ..(1fr,) * 10),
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
]

Essa divisão mostra diferenças claras entre as camadas:
- Nos testes unitários numéricos, como `state_fidelities/` (87,5%), `gradients/` (61,4%) e `primitives/` (52,4%), a maioria das asserções compara números de ponto flutuante dentro de uma tolerância.
- Já em `circuit/`, 75,0% das asserções verificam igualdade exata (e nenhuma usa tolerância), porque esses testes checam apenas quantos _qubits_ e parâmetros o circuito montado possui, sem executá-lo.
- Nos testes de integração de componentes (`neural_networks/`, `kernels/`, `connectors/`), combinam-se checagens de formato (`shape`, `None`) com comparações aproximadas de saídas, gradientes e matrizes de _kernel_.
- Nos testes de sistema (`algorithms/`), apenas 12,5% das asserções (18 de 144) comparam números aproximados diretamente; em vez disso, crescem as checagens de erro/contrato (34) e os limiares mínimos de desempenho (14), como `score > 0.5`.

== Regimes de Execução, Sementes e Indicadores Estatísticos

A busca pelos 30 indicadores nos 80 arquivos revela como o Qiskit Machine Learning controla a aleatoriedade. Conforme mostra a Tabela 4, quase metade dos arquivos trava uma semente aleatória global e usa primitivas determinísticas, enquanto amostragem finita, modelos de ruído e testes estatísticos quase não aparecem.

#ppgsi.table(
  caption: [Presença de indicadores de execução quântica e testes estatísticos nos 80 arquivos],
  source: ppgsi.myself,
  columns: (1.5fr, 1.7cm, 1.8cm, 1fr),
  align: (left, right, right, left),
  header: ([Indicador / recurso], [Arquivos], [% de 80], [Função na suíte]),
  ([`algorithm_globals.random_seed`], [37], [46,3%], [Semente global fixa]),
  ([`QuantumCircuit`], [29], [36,3%], [Montagem direta de circuitos]),
  ([`seed=`], [16], [20,0%], [Semente em primitivas/otimizadores]),
  ([`QMLSampler`], [14], [17,5%], [Primitiva exata padrão (`shots=None`)]),
  ([`QMLEstimator`], [11], [13,8%], [Primitiva exata padrão (`precision=0`)]),
  ([`Statevector`], [11], [13,8%], [Referência exata / análise de estado]),
  ([`transpile` / \ `generate_preset_pass_manager`], [9 / 8], [11,3% / 10,0%], [Adaptação ao _layout_ físico]),
  ([`SparsePauliOp`], [8], [10,0%], [Observáveis de Pauli]),
  ([`GenericBackendV2`], [7], [8,8%], [_Backend_ simulado (sem ruído)]),
  ([`default_shots` / `shots=`], [4 / 3], [5,0% / 3,8%], [Amostragem com _shots_ finitos]),
  ([`StatevectorSampler` / \ `StatevectorEstimator`], [2 / 1], [2,5% / 1,3%], [Primitivas de referência do Qiskit]),
  ([`AerSimulator` / `BasicSimulator` / `NoiseModel`], [0], [0,0%], [Sem simulação com ruído]),
  ([`chisquare` / `kstest` / `scipy.stats` / `tvd` / `hellinger` / `kl_div`], [0], [0,0%], [Sem testes estatísticos formais]),
)

Olhando diretamente para o código de `qiskit_machine_learning/primitives/sampler.py` e `estimator.py`, fica claro o motivo desse comportamento. As classes `QMLSampler` e `QMLEstimator` envolvem as primitivas do Qiskit, mas operam por padrão no *modo analítico exato* (`shots=None` e `default_precision=0.0`). Nesse modo, o simulador não faz sorteios: ele devolve diretamente as probabilidades exatas $|alpha_x|^2$ e os valores esperados exatos $chevron.l psi | O | psi chevron.r$, com desvio padrão zero. Apenas um grupo pequeno -- formado por 7 arquivos com `GenericBackendV2` (todos com `noise_info=False` e `seed=123`) e alguns testes isolados com `shots=10` ou `shots=256` -- realmente executa amostragem finita, e mesmo assim com semente fixa.

= Discussão Crítica e Adequação das Estratégias de Teste

== Asserções Exatas, Tolerâncias Numéricas e Defeitos Identificados

Mesmo que algoritmos quânticos sejam aleatórios por natureza, usar igualdade exata faz sentido nos casos em que o teste verifica apenas estrutura do circuito, dimensões de saída ou o modo exato sem _shots_ (como `atol=0.0, rtol=0.0` em `test/primitives/test_estimator.py`). O problema surge quando essa estratégia aparece em testes com amostragem: em `test/primitives/test_sampler.py`, a comparação entre `QMLSampler(shots=256, seed=123)` e `StatevectorSampler(default_shots=256, seed=123)` exige igualdade exata nas contagens de bits, o que testa apenas se ambos usam o mesmo gerador pseudoaleatório, e não se a distribuição de probabilidade está correta.

Nos testes que usam faixa de tolerância (166 chamadas aproximadas diretas mais cerca de 14 checagens `allclose`/`isclose` dentro de `assertTrue`), as margens variam bastante entre módulos, como mostra a Tabela 5.

#ppgsi.table(
  caption: [Faixas de tolerância numérica encontradas na suíte de testes],
  source: ppgsi.myself,
  columns: (2.6cm, 6.0cm, 3.2cm, 1fr),
  align: (left, left, left, left),
  header: ([Tolerância], [Exemplos de arquivos], [Modo de execução], [O que verifica]),
  ([`atol=0.0` a `1e-12`], [`test_estimator.py`, `test_compute_uncompute.py`, `test_sampler.py`], [Modo exato (`shots=None` / `precision=0`)], [Valores esperados, fidelidades e probabilidades exatas]),
  ([`rtol=1e-4`, `atol=1e-10`], [`test_fidelity_statevector_kernel.py`, `test_fidelity_qkernel.py`], [Modo exato com matrizes fixas], [Matrizes de _kernel_ pré-calculadas]),
  ([`places=3`..`6`, `atol=0.01`], [`test_estimator_gradient.py`, `test_sampler_qnn.py`, `optimizers/`], [Modo exato / otimização clássica], [Gradientes, diferenças finitas (`eps=1e-2`) e mínimos]),
  ([`atol=0.04` a `0.08`], [`test_qbayesian.py`], [Amostragem / rejeição], [Probabilidades da rede bayesiana quântica]),
  ([`atol=0.1` / `places=1`], [`test_estimator_gradient.py`, `test_sampler_qnn.py`], [`GenericBackendV2` com _shots_], [Gradientes com _shots_ e soma de probabilidades $approx 1$]),
  ([`atol=0.3`, `rtol=0.3` / `delta=0.1`], [`TestEstimatorQNNV2` (`test_estimator_qnn.py`)], [`GenericBackendV2` (`default_shots=1e3`, `seed=123`)], [Passagens _forward_/_backward_ e ordem de parâmetros]),
)

Essa variedade de tolerâncias expõe três problemas práticos importantes:

+ *Tolerâncias escolhidas sem base estatística:* Nenhum teste que usa `GenericBackendV2` calcula a tolerância a partir do número de _shots_ $N$. Com $N = 1000$ e um observável $O$ limitado por $norm(O) <= 2$, o erro padrão máximo é cerca de $2 \/ sqrt(1000) approx 0,063$. Ainda assim, `TestEstimatorQNNV2` usa `atol=0.3, rtol=0.3` -- uma margem de quase $5 sigma$ somada a 30% de erro relativo, o que pode deixar passar bugs reais.
+ *Erro no uso do parâmetro posicional `decimal` do NumPy:* O analisador `src/analyze_tests.py` detectou um erro real na linha 175 de `test/neural_networks/test_effective_dimension.py` (Código 2). Na função `np.testing.assert_array_almost_equal(actual, desired, decimal=6)`, o terceiro argumento indica o número inteiro de casas decimais (`1.5 * 10^(-decimal)`), e não uma tolerância absoluta. Ao passar `0.2` nesse campo, o teste aceita uma diferença de até $1,5 times 10^(-0,2) approx 0,9464$ -- quase cinco vezes maior que `0.2`.
+ *Tolerância maior que o próprio erro que o teste deveria pegar:* Em `test/neural_networks/test_estimator_qnn.py` (linhas 551--553), o teste `test_binding_order` checa se os parâmetros de entrada e peso foram ligados na ordem certa. Como mostra o Código 3, o comentário no código explica que o erro antigo produzia `0.00613403` em vez de `0.00040017` -- uma diferença de apenas `0.00573`. Porém, o teste usa `delta=0.1`, uma tolerância 17 vezes maior que o erro. Se o bug voltar, o teste continuará passando.

#ppgsi.code(
  caption: [Uso incorreto do argumento posicional `decimal` em `test_effective_dimension.py` (linha 175)],
  source: ppgsi.myself,
)[```python
effdim1 = global_ed1.get_effective_dimension(self.n_list)
effdim2 = global_ed2.get_effective_dimension(self.n_list)

np.testing.assert_array_almost_equal(effdim1, effdim2, 0.2)
```]

#ppgsi.code(
  caption: [Tolerância `delta=0.1` maior que o erro descrito no comentário em `test_estimator_qnn.py` (linhas 551--553)],
  source: ppgsi.myself,
)[```python
# When parameters were used in circuit order, before being assigned correctly, so inputs
# went to input params, weights to weight params, this gave 0.00613403
self.assertAlmostEqual(res[0][0], 0.00040017, delta=0.1)
```]

== Validação de Fenômenos Quânticos e Lacunas Estatísticas

Avaliando a cobertura dos três fenômenos centrais deste trabalho -- sobreposição, entrelaçamento e estocasticidade -- percebe-se um equilíbrio desigual:

- *Sobreposição:* É bem testada nos testes unitários de primitivas (`test_sampler.py` e `test_estimator.py`), checando a divisão exata `{"0": 0.5, "1": 0.5}` e $chevron.l Z chevron.r = 0$ no estado $H|0 chevron.r$.
- *Entrelaçamento:* Aparece de duas formas muito diferentes. Em `test_sampler.py`, o teste do circuito de Bell (`H` e `CX`) compara apenas as probabilidades na base $Z$ contra um `Statevector`. Como explicado no Capítulo 2, isso não diferencia um estado quântico emaranhado de uma mistura clássica com as mesmas probabilidades. Já em `test/datasets/test_entanglement_concentration.py`, o teste faz uma checagem bem mais forte: calcula o _Concentratable Entanglement_ usando traço parcial (`partial_trace`) e pureza da matriz densidade reduzida em todos os subconjuntos de _qubits_, confirmando que os dados `"easy"` e `"hard"` realmente têm níveis diferentes de entrelaçamento dentro de $plus.minus 0,02$.
- *Estocasticidade e ruído:* É o ponto mais fraco da suíte. Em todos os 80 arquivos, *não existe nenhum teste estatístico formal* (como teste $chi^2$, Kolmogorov-Smirnov, distância de variação total ou divergência de Kullback-Leibler) como os sugeridos na literatura #ppgsi.cite("huang2019statistical", "ali2021assessing"). Mesmo quando `shots=10` aparece em `test_fidelity_statevector_kernel.py`, o teste fixa `algorithm_globals.random_seed = 10598` e compara a saída com uma matriz fixa de uma única execução, sem avaliar o comportamento em várias amostras. Além disso, *0 de 80 arquivos* simulam modelos de ruído (`NoiseModel` ou `AerSimulator`), deixando de testar falhas comuns em hardware @nisq.

Os testes por comparação diferencial (como `QMLSampler` contra `StatevectorSampler`, circuito manual contra `qnn_circuit` e gradientes analíticos contra diferenças finitas com `eps=1e-2` em `test_sampler_qnn.py`) são muito úteis para evitar quebras durante refatorações. O limite dessa técnica é que ambos os lados usam o mesmo ecossistema Qiskit e podem compartilhar o mesmo bug interno.

== Testes de Integração, Exemplares de Boas Práticas e Matriz de Adequação

Nos testes de integração de ponta a ponta em `algorithms/` (`test_vqc.py`, `test_vqr.py`, `test_neural_network_classifier.py`), o critério de sucesso costuma ser um limiar simples como `self.assertGreater(score, 0.5)`. Embora isso evite falhas aleatórias de otimizadores como @cobyla e @spsa, o critério é fraco. Em `test_vqc.py`, o conjunto binário de teste tem apenas 6 amostras (`n_samples=6`) com classes muito separadas (`class_sep=5.0`). Exigir `score > 0.5` em 6 pontos fáceis prova apenas que o código roda sem travar na @api, mas não garante que o modelo quântico aprendeu de verdade.

Por outro lado, o repositório traz excelentes exemplos de testes baseados em invariantes físicos e estruturais. É o caso da verificação de matriz semidefinida positiva (@psd) sob ruído simulado em `test_fidelity_statevector_kernel.py` (exigindo autovalores $>= -10^(-10)$ com `enforce_psd=True`) e do teste de regressão após transpilação em `test/neural_networks/test_sampler_qnn.py` (Código 4). Nele, o teste coloca de propósito os 2 _qubits_ lógicos de um estado de Bell nos _qubits_ físicos `[5, 7]` de um processador simulado de 8 _qubits_ usando `SamplerV2` (evitando `QMLSampler`, que esconderia o problema). Depois, confirma que a saída continua com dimensão $2^2 = 4$ e que a soma das probabilidades segue próxima de $1,0$.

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

O Quadro 1 resume todas as sete estratégias encontradas na suíte, comparando o que cada uma cobre, onde falha e quão adequada é para testar software quântico.

#ppgsi.frame(
  caption: [Comparação e adequação das sete estratégias de teste encontradas no Qiskit Machine Learning],
  source: ppgsi.myself,
  columns: (2.8cm, 2.3cm, 3.1cm, 3.5cm, 2.8cm),
  align: left,
  header: ([Estratégia], [Presença], [O que cobre], [Principais limites], [Adequação]),
  ([Igualdade exata], [37,2% (299)], [Contratos e modo analítico exato], [Falha com _shots_ sem semente; depende do PRNG], [Alta para estrutura; baixa para estocástico]),
  ([Tolerância numérica], [20,7% (166) + ~14], [Expectativas, fidelidades, gradientes], [Margens _ad hoc_ (`0.3`, `delta=0.1`); erro em `decimal=0.2`], [Boa se ligada a $N$ _shots_]),
  ([Limiares (`> 0.5`)], [5,0% (40)], [Treino de modelos em @qml], [Prova só que o código roda em dados muito simples], [Baixa-média (oráculo fraco)]),
  ([Modo exato + semente], [37 arq. com semente], [Sobreposição e interferência ideais], [Não testa variância de _shots_ nem ruído @nisq], [Alta em unitários; incompleta só]),
  ([Teste diferencial], [~10 arquivos], [Consistência entre primitivas e gradientes], [Mesmo ecossistema nos dois lados], [Alta para integração e refatoração]),
  ([Invariantes quânticos], [~15 checagens], [Normalização, @psd, emaranhamento, _layout_], [Pouco usada; Bell checa só a base $Z$], [Muito alta (deveria crescer)]),
  ([Testes estatísticos], [0,0% (0/80)], [Distribuições completas com _shots_], [Não existe em nenhum arquivo], [Essencial (falta na suíte)]),
)

= Diretrizes Propostas para Testes de Programas Quânticos

Com base nos resultados da análise e nas recomendações da literatura #ppgsi.cite("huang2019statistical", "honarvar2020property", "ali2021assessing", "fortunato2022qmutpy"), propõem-se sete diretrizes práticas para melhorar a qualidade de testes em projetos quânticos:

+ *Separar testes determinísticos exatos de testes por amostragem:* Usar primitivas exatas (`QMLSampler(shots=None)` e `QMLEstimator(default_precision=0.0)`) para testar contratos da @api, dimensões de saída e lógica básica de circuitos com rapidez. Criar uma camada separada para testar o comportamento estocástico com _shots_ finitos, sem misturar os dois objetivos.
+ *Calcular tolerâncias a partir do número de _shots_ $N$ e evitar argumentos posicionais ambíguos:* Trocar margens escolhidas no chute (`atol=0.3`, `delta=0.1`) por limites baseados no erro padrão $cal(O)(1 \/ sqrt(N))$ ou em intervalos estatísticos (como Hoeffding). Sempre nomear `atol=` e `rtol=` em `np.testing.assert_allclose`, evitando passar valores decimais posicionais em `assert_array_almost_equal`.
+ *Usar testes estatísticos para validar distribuições de saída:* Ao rodar circuitos com _shots_ finitos, complementar comparações simples com testes de aderência $chi^2$, distância de variação total ou distância de Hellinger entre o histograma medido e a distribuição teórica.
+ *Verificar entrelaçamento além da base computacional $Z$:* Não validar circuitos emaranhados apenas pelas frequências de `00` e `11` na base $Z$. Medir também em bases complementares (como $X$), checar desigualdades de Bell ou usar traço parcial e pureza em simuladores de estado.
+ *Melhorar os critérios de sucesso em testes de integração QML:* Em testes de @vqc, @vqr e @svm quântico, não depender apenas de `score > 0.5`. Verificar também se a função de perda cai ao longo das iterações e comparar o modelo com um classificador de base em conjuntos de dados mais realistas.
+ *Incluir testes controlados com modelos de ruído:* Manter ao menos um conjunto pequeno de testes com ruído simulado (`GenericBackendV2(noise_info=True)` ou `NoiseModel` do Qiskit Aer) para garantir que rotinas como `enforce_psd=True` e filtragem de _qubits_ auxiliares funcionem em condições reais.
+ *Manter testes de transpilação e explicar a origem dos valores esperados:* Repetir a estratégia de `test_postprocess_with_transpiled_layout` sempre que o código receber circuitos transpilados, e registrar nos comentários dos testes como os valores de referência fixos (`CASE_DATA`) foram calculados.

O Quadro 2 resume essas sete diretrizes e o problema que cada uma ajuda a resolver.

#ppgsi.frame(
  caption: [Resumo das sete diretrizes propostas para testes de software quântico],
  source: ppgsi.myself,
  columns: (1.2cm, 4.3cm, 4.5cm, 4.5cm),
  align: (center, left, left, left),
  header: ([ID], [Diretriz], [Problema evitado], [Como aplicar]),
  ([D1], [Separar exato de amostrado], [Misturar teste de contrato com teste estocástico], [Deixar explícito quando usar `shots=None` vs. _shots_ finitos]),
  ([D2], [Tolerâncias ligadas a $N$], [Margens arbitrárias (`0.3`, `delta=0.1`) e erro `decimal=0.2`], [Calcular erro via $1\/sqrt(N)$ e usar `assert_allclose(atol=..., rtol=...)`]),
  ([D3], [Testes estatísticos formais], [Falta total de validação de distribuições (0/80)], [Aplicar $chi^2$, TVD ou distância de Hellinger em histogramas]),
  ([D4], [Checar entrelaçamento em mais bases], [Mistura clássica passar na base $Z$], [Medir em bases $X$/$Z$ ou calcular pureza com `partial_trace`]),
  ([D5], [Oráculos melhores em QML], [Critério fraco (`score > 0.5`) em 6 pontos], [Checar queda da função de perda e comparação com _baseline_]),
  ([D6], [Testes com ruído simulado], [Nenhuma simulação @nisq (0/80 arquivos)], [Usar `NoiseModel` / `noise_info=True` em testes específicos]),
  ([D7], [Testar transpilação e rastrear oráculos], [Erros de _layout_ físico e números sem origem], [Forçar `initial_layout` alto e documentar valores fixos]),
)

= Conclusão

Este trabalho investigou como o Qiskit Machine Learning testa programas híbridos clássico-quânticos usando análise estática baseada na @ast do Python. A criação de `src/analyze_tests.py` corrigiu as falhas dos protótipos iniciais e permitiu mapear todos os 80 arquivos e 803 asserções da suíte, dividindo-os entre testes unitários, de integração de componentes e de sistema.

Os resultados mostram uma prática mista. Por um lado, a suíte possui bons testes estruturais, diferenciais e de invariantes físicos -- como o cálculo de _Concentratable Entanglement_, a correção @psd em _kernels_ e o teste de regressão de _layout_ após transpilação. Por outro lado, o projeto evita testar diretamente a aleatoriedade quântica: suas primitivas padrão (`QMLSampler` e `QMLEstimator`) rodam em modo determinístico exato e quase metade dos arquivos trava sementes aleatórias. Além disso, não há nenhum teste estatístico formal (0/80) nem simulação com ruído (0/80), e o uso de tolerâncias escolhidas sem critério estatístico gerou defeitos reais, como `delta=0.1` escondendo um desvio de `0.00573` e a passagem incorreta de `0.2` para o parâmetro `decimal` do NumPy.

As principais limitações desta pesquisa são o foco exclusivo em análise estática -- sem rodar os testes ou aplicar injeção de falhas -- e o recorte em uma única versão (`3bdcce7`) de um único _framework_. Como trabalhos futuros, sugere-se: (i) usar testes de mutação com o QMutPy #ppgsi.cite("fortunato2022qmutpy") para medir quantos defeitos sobrevivem às tolerâncias atuais; (ii) aplicar o mesmo analisador @ast em outros _frameworks_, como PennyLane e Cirq, para comparar abordagens; e (iii) transformar as sete diretrizes propostas em regras automáticas de verificação estática para uso em integração contínua.

_Nota sobre o uso de Inteligência Artificial:_ Conforme registrado no plano de atividades, ferramentas de Inteligência Artificial generativa foram usadas como apoio para estruturar o analisador estático, revisar o texto e checar a formatação em Typst. Toda a coleta de dados no repositório, a análise técnica e a revisão final são de responsabilidade total do autor.

#ppgsi.references()
