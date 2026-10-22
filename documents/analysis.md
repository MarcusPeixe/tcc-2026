# Análise do plano de atividades e dos testes do Qiskit Machine Learning

## 1. Relação com o plano de atividades

O [`plano de atividades`](./activities-plan.typ) propõe investigar como o Qiskit Machine Learning testa código quântico, com atenção especial a sobreposição, entrelaçamento e resultados estocásticos. Para isso, prevê desenvolver um analisador estático Python com `ast`, localizar e extrair testes e, em seguida, classificá-los qualitativamente. Os resultados esperados são uma análise crítica da adequação das técnicas e diretrizes para testes de programas quânticos.

Esta análise é uma inspeção qualitativa de uma amostra de arquivos em `data/qiskit-machine-learning/test`, selecionada pelos nomes e pelo conteúdo. Ela não representa uma execução da suíte nem uma avaliação exaustiva do repositório. O foco é observar (1) como os dados de teste e objetos quânticos são construídos, (2) como o teste obtém as saídas e (3) como as compara com a referência.

## 2. Testes selecionados

### 2.1 Construção de circuito QNN

Em [`test_qnn_circuit.py`](../data/qiskit-machine-learning/test/circuit/test_qnn_circuit.py), `qnn_circuit` é chamado com diferentes configurações: número de qubits, mapa de características explícito (`pauli_feature_map`) e combinações inválidas de mapa e ansatz (`zz_feature_map`, `real_amplitudes`). O teste não executa nem mede o circuito: examina o objeto retornado, verificando `num_qubits`, o tipo `QuantumCircuit` e o número de parâmetros de entrada e pesos. Casos inválidos usam `assertRaises(QiskitMachineLearningError)`.

**Leitura:** é uma verificação estrutural útil para contratos de construção e validação de entradas, mas não testa a semântica das portas, estados, probabilidades ou entrelaçamento produzidos pelo circuito. O número de parâmetros não garante, por si só, que estejam associados ao papel correto.

### 2.2 `EstimatorQNN`: valores esperados e gradientes

Em [`test_estimator_qnn.py`](../data/qiskit-machine-learning/test/neural_networks/test_estimator_qnn.py), circuitos são construídos com `QuantumCircuit`, portas como `h`, `ry` e `rx`, parâmetros simbólicos e observáveis `SparsePauliOp` (por exemplo, combinações de `Z` e `X`). Há exemplos de um e dois qubits e de diferentes dimensões de entrada e saída. Os circuitos e observáveis são adaptados com um pass manager para o backend de teste; o QNN recebe parâmetros de entrada, pesos, estimador e gradiente de deslocamento de parâmetros.

O teste obtém as saídas por `EstimatorQNN.forward(inputs, weights)` e os gradientes por `backward`. Uma função auxiliar compara esses resultados com valores de referência pré-calculados no dicionário `CASE_DATA`, usando `numpy.testing.assert_allclose`. São verificados os formatos batched e não batched, múltiplos valores de entrada, gradientes de pesos e, quando habilitados, gradientes de entrada; casos sem parâmetros também esperam `None` nas saídas de gradiente correspondentes.

Na classe `TestEstimatorQNNV2`, o estimador usa um `GenericBackendV2` com `seed=123`, sem informação de ruído habilitada, e `default_shots=1e3`. A tolerância da comparação é relativamente ampla (`atol=0.3`, `rtol=0.3`), compatível com uma avaliação por número finito de shots, mas capaz de permitir discrepâncias consideráveis. Em outro caso, o teste constrói um circuito compondo manualmente mapa de características e ansatz e compara forward e backward com os resultados obtidos usando `qnn_circuit`. Para essa comparação entre duas construções, `assert_allclose` também usa a tolerância da classe; o próprio teste atribui diferenças entre gradientes aos shots. Um teste de ordem de binding, por sua vez, compara um valor com `assertAlmostEqual(..., delta=0.1)`.

**Leitura:** há cobertura funcional de observáveis, parâmetros, gradientes e batching, além de comparação entre construções equivalentes. O backend com shots aproxima um contexto estocástico, enquanto seed e tolerâncias tornam explícito o controle da variabilidade. Contudo, a referência numérica pré-calculada não é recalculada dentro do teste, e a tolerância ampla reduz a capacidade de detectar certos erros. Seria útil documentar a origem de cada referência e justificar tolerâncias por cenário; a comparação entre circuitos equivalentes é forte para regressões de integração, mas não constitui uma validação independente da física do resultado.

### 2.3 `SamplerQNN`: distribuições, forma e gradientes

Em [`test_sampler_qnn.py`](../data/qiskit-machine-learning/test/neural_networks/test_sampler_qnn.py), a configuração comum cria um circuito de dois qubits com `zz_feature_map` e `real_amplitudes`, mede todos os qubits e guarda separadamente parâmetros de entrada e pesos. A QNN pode receber uma função `interpret` (paridade ou uma transformação vetorial), formato denso ou esparso e diferentes samplers: padrão, com `default_shots=100` e seed, ou `SamplerV2` conectado a um backend de teste.

O teste chama `forward` e `backward`. A rotina `_verify_qnn` verifica tipo e dimensões das saídas e gradientes e se os gradientes são `None` quando não se aplicam. Isso testa o contrato de formatos, mas, em boa parte dessa rotina, não compara as probabilidades com uma distribuição física esperada. O teste de gradiente calcula diferenças finitas centrais a partir de dois forwards por parâmetro, com `eps=1e-2`, e compara o maior erro absoluto com zero até três casas decimais. Portanto, o próprio cálculo da referência também usa a QNN, mas por uma via numérica diferente do gradiente analítico.

Em `test_qnn_qc_circuit_construction`, constroem-se duas versões do circuito — uma composta manualmente e outra retornada por `qnn_circuit` — e configura-se `Sampler(default_shots=128, seed=123)`. Seus forwards e gradientes são comparados por `assert_array_almost_equal`, sem tolerâncias explicitadas no ponto de chamada. É uma verificação de equivalência relativa entre as construções, não uma comparação com valores probabilísticos de referência.

Há também uma regressão de layout após transpilation. Um circuito de dois qubits com `H`, `CX` e medidas é transpiliado para backend de oito qubits, com os qubits lógicos em posições físicas altas. O teste mede a saída com `SamplerV2`, verifica que a QNN continua tendo dimensão lógica `2**2` em vez de `2**8` e exige que a soma das probabilidades seja aproximadamente 1 (`assertAlmostEqual`, `places=1`). O caso detecta descarte incorreto de resultados de medida na conversão de bits físicos para lógicos. Ele é um exemplo direto de teste de regressão que liga a configuração do circuito à propriedade probabilística a preservar.

**Leitura:** esta família cobre bem a forma das distribuições, o processamento de resultados, seeds/shots e gradientes. Entretanto, shape correto e massa total aproximadamente 1 não garantem que cada probabilidade esteja correta. A comparação com distribuição de referência ou invariantes adicionais reforçaria esses testes. A função de interpretação também transforma os resultados medidos e merece ser distinguida da distribuição bruta na análise automatizada.

### 2.4 `QMLSampler`: probabilidades exatas e amostradas

Em [`test_sampler.py`](../data/qiskit-machine-learning/test/primitives/test_sampler.py), casos simples criam circuitos com um qubit e medida, aplicando `H` ou `RY` parametrizada. No modo exato (`QMLSampler()` sem shots), a distribuição de `H` é comparada com `{"0": 0.5, "1": 0.5}` usando tolerância absoluta `1e-12` e relativa zero; `get_counts()` também é esperado como `{"0": 1, "1": 1}` nesse modo. O teste valida metadados de execução exata e confirma que um override de shots não altera o resultado exato.

Para um circuito Bell (`H` seguido de `CX`), com dois registradores clássicos, a saída de `join_data(...).get_probabilities()` é comparada com probabilidades calculadas por `Statevector.from_instruction` após remover as medidas. No caso do sweep de parâmetros, duas atribuições de `theta` (`0` e `pi`) são avaliadas e comparadas individualmente com a referência de statevector. No modo amostrado, `QMLSampler(shots=256, seed=123)` é comparado com `StatevectorSampler(default_shots=256, seed=123)` pela igualdade exata dos contadores.

**Leitura:** esses casos exercitam explicitamente distribuição de sobreposição e correlação de um estado Bell, além da diferença entre modo exato e modo de shots. A referência para probabilidades é um statevector, o que é apropriado para o simulador ideal, mas compartilha componentes do ecossistema Qiskit e não é um oráculo independente do framework. A igualdade exata de contagens depende de seeds iguais e comportamento determinístico compatível entre implementações; para validar propriedades gerais do amostrador, intervalos estatísticos ou comparação de distribuições seriam menos frágeis. O circuito Bell valida a distribuição na base computacional, mas essa distribuição isolada não distingue o estado emaranhado de uma mistura clássica com as mesmas probabilidades.

### 2.5 `FidelityStatevectorKernel`: matriz de kernel e ruído de shots

Em [`test_fidelity_statevector_kernel.py`](../data/qiskit-machine-learning/test/kernels/test_fidelity_statevector_kernel.py), os dados são vetores numéricos fixos e os circuitos de codificação são mapas `z_feature_map` ou `zz_feature_map`. `FidelityStatevectorKernel.evaluate` produz matrizes simétricas ou retangulares, comparadas com matrizes de referência constantes por `assert_allclose(rtol=1e-4, atol=1e-10)`. Também há verificações de entrada inválida e de integração com `SVC` do scikit-learn: o kernel callable ou pré-computado é usado no treino e avaliação, com score esperado igual a 1.0 em uma amostra fixa.

`test_with_shot_noise` configura `shots=10` e `enforce_psd=False`, avalia três exemplos e compara a matriz com valores fixos via `assert_array_almost_equal`. O gerador global tem seed estabelecida no `setUp` (`algorithm_globals.random_seed = 10598`), o que controla a reprodutibilidade do teste. Outro teste injeta artificialmente ruído via `_add_shot_noise` e verifica os autovalores da matriz antes e depois de impor PSD, permitindo autovalores até `-1e-10`.

**Leitura:** os testes avaliam saídas numéricas do kernel com matrizes explícitas, integridade de forma/simetria e uma propriedade algébrica (semidefinição positiva). A configuração por seed permite testar uma instância específica de ruído, mas não mede a robustez estatística em várias amostras ou escalas de shots. A injeção de ruído controlada é eficaz para testar o ramo de correção PSD, embora não represente por si só um modelo realista de hardware.

### 2.6 Primitiva `QMLEstimator` e gradientes

Em [`test_estimator.py`](../data/qiskit-machine-learning/test/primitives/test_estimator.py), um circuito de um qubit com `H` mede o valor esperado de `Z`, cuja referência exata é zero; outro aplica `X` e espera valor esperado `-1`. O resultado é acessado por `run(...).result()[0]`, em `data.evs` e `data.stds`. `assert_allclose` com `atol=0` e `rtol=0` compara valores e desvios no modo exato, também verificando metadados. O teste confronta QMLEstimator com `StatevectorEstimator` e valida que três codificações de observável (mapping, label e `SparsePauliOp`) produzem a mesma saída.

Em [`test_estimator_gradient.py`](../data/qiskit-machine-learning/test/gradients/test_estimator_gradient.py), circuitos parametrizados com portas `H`, `P`, `U`, entre outras, combinam-se com observáveis Pauli. O gradiente é obtido por `gradient.run(...).result().gradients` e comparado com valores analíticos conhecidos via `assertAlmostEqual(..., 3)` ou `assert_allclose(atol=1e-3)`. Alguns casos exercitam diferentes implementações de gradiente e diferentes valores de parâmetros.

**Leitura:** são bons exemplos de oráculos concretos para expectativas e derivadas, incluindo comparações exatas no modo determinístico e aproximações decimais para gradientes. Eles validam algoritmos de estimativa e cálculo de gradiente, não a existência de sobreposição ou emaranhamento como propriedade geral.

## 3. Síntese crítica em relação aos objetivos

Na amostra, são identificados quatro estilos complementares de validação:

1. **Estrutural:** tipo do circuito, qubits, parâmetros, shape e metadados.
2. **Referência numérica:** valores esperados ou matrizes fixas comparados com `assert_allclose`, tolerâncias absolutas/relativas ou casas decimais.
3. **Comparação diferencial:** implementação QML contra primitiva de referência, circuito equivalente, ou gradiente analítico contra diferenças finitas.
4. **Propriedades/invariantes:** normalização de probabilidades, simetria e PSD de matrizes, além de comportamento de validação e exceções.

O repositório amostrado inclui simuladores de statevector e backends de teste, execução exata, shots finitos e seeds. Isso permite cobrir aspectos quânticos de forma prática e reprodutível. A sobreposição aparece diretamente na distribuição uniforme de `H`; as correlações do circuito Bell aparecem na comparação com statevector; e a variabilidade por shots é abordada em QNN, sampler e kernel. Ainda assim, cobertura desses fenômenos não equivale a uma medição geral das propriedades quânticas: probabilidades numa única base podem não distinguir estados diferentes, e várias comparações são entre implementações do mesmo ecossistema ou contra valores pré-computados.

Assim, a amostra apoia uma conclusão equilibrada para o resultado esperado do plano: o Qiskit Machine Learning combina testes clássicos de contrato com oráculos numéricos e testes de integração que capturam comportamentos quânticos, mas a adequação estatística depende das tolerâncias, seeds e número de shots. A análise completa deve considerar todos os testes e versões/dependências antes de generalizar.

## 4. Implicações para o analisador estático e diretrizes

Uma extração baseada apenas em nomes `test_*` e classes de teste localiza bons pontos de partida, mas não basta para reconstruir a técnica de validação. Nesta amostra, dados e asserções estão frequentemente em helpers (`_test_network_passes`, `_verify_qnn`), fixtures (`setUp`), dicionários de referência (`CASE_DATA`), decoradores de parametrização e funções locais (`interpret`). Um analisador baseado em AST deveria relacionar pelo menos:

- a construção/configuração dos objetos (circuito, portas, parâmetros, observável, simulador, backend, shots e seed);
- a chamada que executa ou mede (`forward`, `backward`, `evaluate`, `run`, `result`, extração de probabilidades/contagens);
- a origem da referência esperada (literal, fórmula, statevector, outra implementação, diferença finita ou invariante);
- a forma de comparação (assertion, tolerâncias, igualdade, métrica de classificação) e seu contexto;
- o regime de execução (exato ou amostrado), incluindo parâmetros de reprodutibilidade.

Como diretrizes derivadas desta amostra, recomenda-se explicitar no teste a origem da referência e a justificativa de tolerâncias; separar comparação de distribuições de checks apenas de shape/normalização; cobrir um circuito de emaranhamento com uma propriedade que não possa ser inferida somente das probabilidades em uma base; e complementar seeds fixas com testes estatísticos apropriados quando o requisito for robustez sob amostragem. Esses pontos constituem propostas para o relatório, não afirmações de ausência em todo o repositório.
