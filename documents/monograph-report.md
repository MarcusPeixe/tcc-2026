# Comprehensive Analysis Report for the TCC Monograph: Static Analysis of Quantum Software Testing in Qiskit Machine Learning

> **Target Monograph:** [documents/monograph/main.typ](file:///Users/markids/Programs/tcc-2026/documents/monograph/main.typ)  
> **Aligned Activities Plan:** [documents/activities-plan/main.typ](file:///Users/markids/Programs/tcc-2026/documents/activities-plan/main.typ)  
> **Analyzed Repository Snapshot:** [data/qiskit-machine-learning](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning) — commit `3bdcce7` (`0.9.0-23-g3bdcce7`), 80 Python files under `test/`

---

## 1. Executive Summary & Alignment with the Activities Plan

This report consolidates everything that should be included in the undergraduate thesis monograph (*Trabalho de Conclusão de Curso* — TCC) at EACH-USP, based on the project defined in [documents/activities-plan/main.typ](file:///Users/markids/Programs/tcc-2026/documents/activities-plan/main.typ):

- **Title:** *Análise Estática de Testes de Software Quântico: Um Estudo de Caso no Framework Qiskit Machine Learning*
- **Author:** Marcus Vinícius Araújo Peixoto
- **Advisor:** Prof. Dr. Marcos Lordello Chaim
- **Institution:** Escola de Artes, Ciências e Humanidades — Universidade de São Paulo (EACH-USP), Curso de Bacharelado em Sistemas de Informação, 2026.

### Mapping to the Activities Plan Objectives & Expected Results

| Activities Plan Component | How This Analysis Fulfills It | Monograph Chapter Target |
| :--- | :--- | :--- |
| **Objective 1:** Develop a Python `ast` static analyzer (compiler front-end style) | Evaluates the prototype scripts ([src/get-all-tests.py](file:///Users/markids/Programs/tcc-2026/src/get-all-tests.py) and [src/get-all-asserts.py](file:///Users/markids/Programs/tcc-2026/src/get-all-asserts.py)), identifies their blind spots, and specifies a 5-dimension AST extraction architecture. | Cap. 3 — Metodologia e Ferramenta de Análise Estática |
| **Objective 2:** Automatically locate and extract test code from Qiskit Machine Learning | Scans all 80 `.py` test files (`69` test classes, `407` `test_*` methods, `11` assertion-bearing helpers, `803` total assertions) across 12 test areas. | Cap. 3 & Cap. 4 |
| **Objective 3:** Qualitatively inspect extracted tests for quantum phenomena coverage | Examines how unit and integration tests construct circuits, run exact vs. shot-based primitives, and validate superposition, entanglement, gradients, and stochasticity. | Cap. 4 & Cap. 5 |
| **Objective 4:** Produce a consolidated report categorizing IBM/Qiskit ML validation approaches | Establishes a 7-strategy taxonomy, unit-vs.-integration testing pyramid, and quantitative distribution tables across all 12 subdirectories. | Cap. 4 — Resultados da Análise do Repositório |
| **Expected Result 1:** Critical evaluation of test technique suitability for stochastic quantum code | Evaluates each assertion/oracle strategy (exact equality, floating-point tolerances, ML thresholds, deterministic statevector fallback, differential testing, invariants) and exposes concrete flaws. | Cap. 5 — Discussão Crítica e Adequação das Técnicas |
| **Expected Result 2:** Formal guidelines for quantum software developers | Proposes 7 actionable, empirically grounded guidelines for testing hybrid classical–quantum software. | Cap. 6 — Diretrizes Propostas para Testes de Software Quântico |

### Key Headline Finding

While quantum algorithms are fundamentally stochastic and approximate, **Qiskit Machine Learning's test suite achieves CI determinism primarily by bypassing quantum sampling**: its custom wrappers `QMLSampler` (default `shots=None`) and `QMLEstimator` (default `default_precision=0.0`) compute **exact analytic statevector outputs**, and `37` of `80` test files pin `algorithm_globals.random_seed`. Across all `80` test files, **exact equality (`37.2%`) still outnumbers approximate numeric assertions (`20.7%`)**, **zero files (`0/80`) use statistical hypothesis tests** (such as $\chi^2$, Kolmogorov–Smirnov, or total variation distance), and **zero files (`0/80`) enable hardware noise models**. Where finite-shot simulation is used, tests rely on **ad-hoc floating-point tolerances** (ranging from `1e-16` up to `atol=0.3, rtol=0.3`) or weak ML accuracy thresholds (`score > 0.5`) rather than shot-derived statistical confidence bounds.

---

## 2. Why Testing Quantum Algorithms Differs from Classical Software Testing

This section provides the theoretical foundation for **Chapter 2 (Fundamentação Teórica)** of the monograph, explaining *why* classical testing assumptions break down when applied to quantum and hybrid quantum–classical programs.

### 2.1 Superposition, Interference, and Measurement Collapse
In classical software, developers can inspect internal program state (variables, memory arrays, intermediate return values) via breakpoints or assertions without altering program execution. In quantum computing, a $n$-qubit register exists in a complex superposition $|\psi\rangle = \sum_{x \in \{0,1\}^n} \alpha_x |x\rangle$ ($\sum |\alpha_x|^2 = 1$). Reading out the state collapses it probabilistically to a single basis bitstring $|x\rangle$ with probability $|\alpha_x|^2$, destroying phase and amplitude information in a single shot. Consequently:
- Mid-circuit assertions on real quantum hardware cannot simply read amplitudes without disturbing downstream computation (`huang2019statistical`; `miranskyy2019software`).
- Tests must either verify **observable outputs** after measurement or rely on **classical statevector simulators** (available only for small qubit counts during development).

### 2.2 Inherent Stochasticity and Finite-Shot Sampling Error
Classical deterministic functions satisfy `f(x) == expected`. By contrast, a quantum program executed with $N$ shots produces empirical bitstring counts $c_x$ and relative frequencies $\hat{p}_x = c_x / N$, or empirical expectation estimates $\hat{E} = \langle \psi | O | \psi \rangle + \varepsilon_N$.
- Because measurement outcomes follow a multinomial (or binomial/Pauli-sample) distribution, the standard error scales as $\mathcal{O}(1/\sqrt{N})$.
- Even for a completely bug-free circuit, `actual == expected` will fail with overwhelming probability for non-trivial superpositions.
- Therefore, testing stochastic quantum outputs requires **approximate numeric assertions** (checking that a floating-point estimate lies within a tolerated range $\delta$ of the expected value) or **statistical distribution tests** (comparing empirical samples against a theoretical probability distribution).

### 2.3 Entanglement and Basis-Dependence of Measurements
Testing whether a circuit produces entanglement is subtly harder than checking bitstring frequencies:
- A Bell state $|\Phi^+\rangle = \frac{1}{\sqrt{2}}(|00\rangle + |11\rangle)$ measured in the computational ($Z$) basis yields $P(00) = 0.5$ and $P(11) = 0.5$.
- However, a **classical incoherent mixed state** $\rho_{\text{mix}} = \frac{1}{2}|00\rangle\langle 00| + \frac{1}{2}|11\rangle\langle 11|$ produces the *exact same* $Z$-basis probabilities, despite having zero entanglement and zero off-diagonal quantum coherence.
- Validating true quantum entanglement requires either: (a) measuring in **multiple non-commuting bases** (e.g., $X$ and $Z$ or Bell/CHSH correlators), (b) inspecting the full statevector/density matrix via **partial trace and purity/entanglement measures** (when running on a simulator), or (c) state tomography.

### 2.4 The Quantum Test Oracle Problem
Because classical simulation of an arbitrary $n$-qubit quantum state requires $\mathcal{O}(2^n)$ complex amplitudes, computing an independent ground-truth oracle becomes intractable as $n$ grows (`murillo2024`). Test suites must work around the oracle problem using:
1. **Small-qubit analytical circuits** ($n = 1, 2, 3$) where probabilities, expectations, and parameter-shift gradients can be derived by hand.
2. **Statevector oracles** (`Statevector.from_instruction`), which compute exact amplitudes classically for small circuits.
3. **Differential oracles** (comparing two equivalent implementations or comparing analytic gradients against finite differences).
4. **Property/invariant oracles** (probability normalization $\sum_x p_x = 1$, unitarity, symmetry, positive semi-definiteness of kernel matrices).

### 2.5 Hardware Noise, Decoherence, and Transpilation
On NISQ (*Noisy Intermediate-Scale Quantum*) devices or noisy simulators, gate errors, readout errors, and decoherence bias the measured distribution away from ideal Born probabilities. Furthermore, **transpilation** maps logical qubits onto physical topology (often inserting SWAP gates and ancilla qubits), which can introduce indexing and bit-ordering bugs if post-processing assumes logical-to-physical identity.

### 2.6 Hybrid Classical–Quantum Complexity in QML
In Quantum Machine Learning (`biamonte2017quantum`; `schuld2021machine`), quantum circuits sit inside a classical optimization loop:
- **Feature maps** encode classical vectors $\vec{x}$ into quantum states $|\phi(\vec{x})\rangle$.
- **Parameterized ansätze** $U(\vec{\theta})$ are optimized by classical algorithms (COBYLA, SPSA, ADAM, L-BFGS-B) using quantum gradients (parameter-shift rule, linear combination of unitaries, SPSA gradients).
- **End-to-end algorithms** (VQC, VQR, QSVC, PegasosQSVC) output ML predictions and accuracy scores.
This creates **stacked sources of approximation and randomness**: dataset generation randomness, initial weight randomness, finite-shot circuit estimation, stochastic optimizers (e.g., SPSA), and ML evaluation discreteness.

### Recommended Bibliography Additions for the Monograph
Your existing [documents/activities-plan/referencias.bib](file:///Users/markids/Programs/tcc-2026/documents/activities-plan/referencias.bib) already includes 9 strong references (`qiskit_ml`, `python_ast`, `murillo2024`, `aho2006compilers`, `nielson2015principles`, `huang2019statistical`, `miranskyy2019software`, `schuld2021machine`, `biamonte2017quantum`). For the monograph's literature review on quantum testing strategies, consider adding:
- **Ali, S., Arcaini, P., Wang, X., & Yue, T. (2021)** — *Assessing the Effectiveness of Input and Output Coverage Criteria for Testing Quantum Programs* (ICST 2021) — defines input/output coverage and probabilistic oracle checks (*wrong output* vs. *unexpected output probability*).
- **Wang, J., Gao, M., Jiang, Y., et al. (2021)** — *QuanFuzz: Fuzz Testing of Quantum Program* / **Quito** — coverage-guided and statistical testing of quantum circuits.
- **Honarvar, S., Mousavi, M. R., & Nagarajan, R. (2020)** — *Property-Based Testing of Quantum Programs in Q#* (ICSEW 2020) — property-based and statistical assertions for superposition and entanglement.
- **Fortunato, D., Campos, J., & Abreu, R. (2022)** — *QMutPy: A Mutation Testing Tool for Quantum Algorithms and Applications in Qiskit* (ISSTA 2022) — demonstrates why weak assertions fail to kill quantum mutants.
- **Paltenghi, M., & Pradel, M. (2023/2024)** — empirical studies of bugs and testing practices in quantum computing platforms (including Qiskit).

---

## 3. Static Analysis Methodology & Evolution of the AST Tooling

This section informs **Chapter 3 (Materiais e Métodos)**, showing both what your current prototype scripts achieve and how the AST analyzer should be extended for the final TCC deliverable.

### 3.1 Review of Existing Prototype Scripts
The repository currently contains two prototype scripts using Python's `ast` module:
1. [src/get-all-tests.py](file:///Users/markids/Programs/tcc-2026/src/get-all-tests.py): Uses `ast.NodeVisitor` (`TestCollector`) to collect every `FunctionDef` whose name starts with `test_` across `data/qiskit-machine-learning/test/`.
2. [src/get-all-asserts.py](file:///Users/markids/Programs/tcc-2026/src/get-all-asserts.py): Visits `Test*` classes and `test_*` methods, maintains a `context_stack`, extracts `self.assert*` calls, and formats them alongside `unittest.TestCase` docstrings into [documents/assertions-report.md](file:///Users/markids/Programs/tcc-2026/documents/assertions-report.md).

### 3.2 Limitations Identified in the Prototype vs. Full AST Scan
Running a complete AST scan across the entire `test/` directory revealed **five concrete blind spots** in [src/get-all-asserts.py](file:///Users/markids/Programs/tcc-2026/src/get-all-asserts.py):

| Blind Spot in Prototype | Exact Impact on Qiskit ML Suite | Why It Matters for the Monograph |
| :--- | :--- | :--- |
| **1. Glob pattern `*/**/*.py`** | Skips the **5 top-level files** directly inside `test/` (including `test/test_readme_sample.py` and test base classes). | Misses top-level end-to-end smoke tests; use `rglob("*.py")` instead. |
| **2. Only `self.assert*` calls matched** | Misses **155 NumPy / standalone assertions**: `np.testing.assert_allclose` (`81`), `np.testing.assert_array_equal` (`25`), `np.testing.assert_array_almost_equal` (`22`), `np.testing.assert_almost_equal` (`11`), imported `assert_allclose` (`11`), `np.testing.assert_equal` (`5`), plus `1` bare `assert` and `2` mock assertions. | NumPy's `assert_allclose` and `assert_array_almost_equal` are the **primary numeric tolerance mechanisms** for quantum tensors, gradients, and kernels! |
| **3. Only visits `Test*` -> `test_*`** | Misses **45 assertions** inside **11 non-`test_*` helper methods** (e.g., `_test_network_passes` in `test_estimator_qnn.py`, `_verify_qnn` in `test_sampler_qnn.py`, `_assert_prob_dict_close` in `test_sampler.py`). | Critical QNN and primitive validations live in helper methods called by `test_*` functions. |
| **4. Blind to wrapped boolean expressions** | `self.assertTrue(...)` / `self.assertFalse(...)` wrap **23 numeric/tolerance checks** (e.g., `self.assertTrue(np.allclose(...))`, `self.assertTrue(np.isclose(...))`, `self.assertTrue(abs(...) < 0.02)`). | Classifying `assertTrue` purely as "boolean" hides approximate floating-point comparisons in `test_qbayesian.py`, `test_entanglement_concentration.py`, and `optimizers/`. |
| **5. No execution-regime context** | Does not extract `shots`, `default_shots`, `default_precision`, `seed`, `random_seed`, `QMLSampler` vs. `SamplerV2`, `GenericBackendV2`, or `@ddt` decorators (`35` classes, `105` methods). | An assertion like `assertAlmostEqual(a, b, places=1)` means something completely different in exact statevector mode vs. 1,000-shot sampling mode. |

### 3.3 Recommended 5-Dimension AST Extraction Model
For the final static analyzer in your monograph, each extracted test unit should be represented as a structured record capturing five AST-derived dimensions:
1. **Test Structure & Parametrization:** File path, test class, `@ddt` / `@data` / `@idata` / `@unpack` cases, helper call graph (`test_*` $\rightarrow$ `_helper`).
2. **Quantum & ML Object Construction:** Circuit builders (`QuantumCircuit`, `qnn_circuit`, `zz_feature_map`, `real_amplitudes`), parameterized gates, observables (`SparsePauliOp`), and QML models (`SamplerQNN`, `EstimatorQNN`, `VQC`, `FidelityStatevectorKernel`).
3. **Execution Regime & Reproducibility:** Primitive/backend (`QMLSampler`, `QMLEstimator`, `StatevectorSampler`, `SamplerV2`, `GenericBackendV2`), `shots` / `default_shots` / `default_precision`, `noise_info`, `transpile` / pass managers, and `algorithm_globals.random_seed` or `seed=`.
4. **Oracle Provenance:** Hardcoded constants (`CASE_DATA`, analytic formula), `Statevector.from_instruction`, differential implementation (`QMLSampler` vs. `StatevectorSampler`), finite differences, or mathematical invariant (sum to 1, PSD eigenvalues, unit norm).
5. **Assertion & Tolerance Semantics:** Normalized assertion family (exact, approximate, threshold, structural, exception, boolean-wrapped numeric) and extracted tolerance parameters (`atol`, `rtol`, `delta`, `places`, `decimal`).

---

## 4. Empirical Overview of the Qiskit Machine Learning Test Suite

This section provides the quantitative data for **Chapter 4 (Análise do Repositório)**, derived from a full AST inspection of all **80 Python files** in [data/qiskit-machine-learning/test](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning/test) at commit `3bdcce7` (`0.9.0-23-g3bdcce7`).

### 4.1 Global Suite Metrics

| Metric | Count | Notes |
| :--- | :---: | :--- |
| Total `.py` files in `test/` | **80** | Distributed across 11 subdirectories + 5 root files |
| Test classes (`Test*` / `*TestCase`) | **69** | `35` (`50.7%`) decorated with `@ddt` |
| Test methods (`def test_*`) | **407** | `105` (`25.8%`) parametrized with `@data` / `@idata` |
| Helper functions containing assertions | **11** | Non-`test_*` helpers (e.g., `_verify_qnn`, `_test_network_passes`) |
| **Total assertions extracted** | **803** | `758` inside `test_*` methods (`94.4%`); `45` in helpers (`5.6%`) |
| Assertions with explicit tolerance kwargs (`atol`/`rtol`/`delta`/`places`/`decimal`) | **110** | Plus additional positional `places`/`decimal` or default tolerances |

### 4.2 Distribution of Assertion Functions and Categories

| Category | Count | Share | Specific Functions Observed (`count` / `#files`) |
| :--- | :---: | :---: | :--- |
| **Exact Equality** | **299** | **37.2%** | `self.assertEqual` (`255` / 37), `np.testing.assert_array_equal` (`25` / 7), `self.assertNotEqual` (`8` / 3), `np.testing.assert_equal` (`5` / 3), `self.assertListEqual` (`3` / 1), `self.assertDictEqual` (`3` / 1) |
| **Approximate Numeric** | **166** | **20.7%** | `np.testing.assert_allclose` (`81` / 12), `self.assertAlmostEqual` (`41` / 13), `np.testing.assert_array_almost_equal` (`22` / 17), `np.testing.assert_almost_equal` (`11` / 4), `assert_allclose` (`11` / 2) |
| **Exception & Warning** | **129** | **16.1%** | `self.assertRaises` (`121` / 33), `self.assertWarns` (`4` / 4), `self.fail` (`4` / 2) |
| **Boolean General** | **75** | **9.3%** | `self.assertTrue` (`58` non-numeric), `self.assertFalse` (`16` non-numeric), bare `assert` (`1`) |
| **Structural / Type / Membership** | **69** | **8.6%** | `self.assertIsInstance` (`22` / 12), `self.assertIsNone` (`18` / 8), `self.assertIn` (`16` / 6), `self.assertIsNotNone` (`12` / 6), `self.assertRegex` (`1` / 1) |
| **Threshold / Inequality** | **40** | **5.0%** | `self.assertGreater` (`17` / 8), `self.assertLess` (`9` / 5), `self.assertGreaterEqual` (`7` / 5), `self.assertLessEqual` (`7` / 2) |
| **Boolean-Wrapped Numeric** | **23** | **2.9%** | `self.assertTrue`/`False` wrapping `np.allclose`, `np.isclose`, `abs(a - b) < tol`, `np.all(x >= lb)`, or sign-agreement checks |
| **Mock / Other** | **2** | **0.2%** | `assert_called_once_with` (`1`), `assert_not_called` (`1`) |
| **Total** | **803** | **100.0%** | **80 files** |

> [!NOTE]
> Even if we combine **Approximate Numeric (`166`)**, **Threshold/Inequality (`40`)**, and **Boolean-Wrapped Numeric (`23`)**, only **229 of 803 assertions (`28.5%`)** perform tolerance-based or range-based numerical validation, whereas **37.2%** check exact equality and **16.1%** check exceptions/warnings.

### 4.3 Breakdown by Test Subdirectory

| Subdirectory | Files | Total | Approx. Numeric | Threshold | Exact Equality | Exception / Warn | Structural / Type | Bool Numeric | Bool General | Mock |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| `algorithms/` | 15 | 144 | 18 | 14 | 36 | 34 | 16 | 6 | 20 | 0 |
| `optimizers/` | 12 | 133 | 13 | 13 | 57 | 7 | 21 | 12 | 10 | 0 |
| `datasets/` | 4 | 131 | 14 | 4 | 73 | 15 | 11 | 4 | 10 | 0 |
| `gradients/` | 6 | 101 | 62 | 1 | 16 | 19 | 0 | 0 | 3 | 0 |
| `kernels/` | 6 | 79 | 7 | 4 | 40 | 23 | 0 | 0 | 5 | 0 |
| `utils/` | 11 | 68 | 4 | 0 | 27 | 17 | 12 | 1 | 5 | 2 |
| `neural_networks/` | 5 | 67 | 18 | 2 | 24 | 3 | 8 | 0 | 12 | 0 |
| `circuit/` | 3 | 24 | 0 | 1 | 18 | 4 | 0 | 0 | 1 | 0 |
| `primitives/` | 3 | 21 | 11 | 0 | 6 | 0 | 1 | 0 | 3 | 0 |
| `state_fidelities/` | 2 | 16 | 14 | 0 | 0 | 2 | 0 | 0 | 0 | 0 |
| `connectors/` | 8 | 15 | 5 | 0 | 2 | 2 | 0 | 0 | 6 | 0 |
| `(root)` (`test/*.py`) | 5 | 4 | 0 | 1 | 0 | 3 | 0 | 0 | 0 | 0 |
| **Total** | **80** | **803** | **166** | **40** | **299** | **129** | **69** | **23** | **75** | **2** |

**Key structural patterns visible in this table:**
- **`gradients/` (`61.4%` approx)**, **`state_fidelities/` (`87.5%` approx)**, and **`primitives/` (`52.4%` approx)** are the core numerical-quantum testing modules, dominated by floating-point closeness checks.
- **`circuit/` (`75.0%` exact, `0%` approx)** tests circuit construction purely structurally (qubit counts, parameter counts, `QuantumCircuit` type, errors).
- **`algorithms/`** and **`optimizers/`** concentrate almost all **threshold assertions (`27/40`)** and many **boolean-wrapped numeric checks (`18/23`)**, reflecting convergence bounds and classification accuracy checks.

### 4.4 Quantum Execution Mechanisms & Statistical Indicators Across the 80 Files

| Indicator / API | Files Containing It | Share of 80 Files | Significance |
| :--- | :---: | :---: | :--- |
| `algorithm_globals.random_seed` (`random_seed`) | **37** | 46.3% | Global PRNG seeding for reproducible datasets, weights, and sampling |
| `QuantumCircuit` | **29** | 36.3% | Direct quantum circuit construction in tests |
| `seed=` | **16** | 20.0% | Explicit primitive/backend/optimizer seed pinning |
| `QMLSampler` | **14** | 17.5% | Default exact-mode statevector sampler wrapper (`shots=None`) |
| `QMLEstimator` | **11** | 13.8% | Default exact-mode statevector estimator wrapper (`default_precision=0.0`) |
| `Statevector` | **11** | 13.8% | Exact statevector oracle or fidelity/entanglement calculation |
| `transpile` / `generate_preset_pass_manager` | **9** / **8** | 11.3% / 10.0% | ISA transpilation & physical layout adaptation |
| `SparsePauliOp` | **8** | 10.0% | Pauli observables for expectation estimation |
| `GenericBackendV2` | **7** | 8.8% | Mock hardware backend (`noise_info=False` in all inspected usages) |
| `default_shots` / `shots=` | **4** / **3** | 5.0% / 3.8% | Finite-shot sampling execution |
| `StatevectorSampler` / `StatevectorEstimator` | **2** / **1** | 2.5% / 1.3% | Qiskit core reference primitives |
| **`AerSimulator` / `BasicSimulator` / `NoiseModel`** | **0** | **0.0%** | **No noisy hardware-model execution in the test suite** |
| **`chisquare` / `kstest` / `scipy.stats` / `pvalue` / `kl_div` / `wasserstein` / `hellinger` / `tvd`** | **0** | **0.0%** | **No formal statistical hypothesis tests or distribution-divergence assertions anywhere in the suite** |

The **7 files** using `shots=` / `default_shots` / `GenericBackendV2` are:
1. [test/algorithms/classifiers/test_vqc.py](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning/test/algorithms/classifiers/test_vqc.py) (`GenericBackendV2(noise_info=False, seed=123)`, `default_shots=10000`)
2. [test/algorithms/regressors/test_vqr.py](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning/test/algorithms/regressors/test_vqr.py) (`GenericBackendV2`)
3. [test/algorithms/inference/test_qbayesian.py](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning/test/algorithms/inference/test_qbayesian.py) (`GenericBackendV2`)
4. [test/gradients/test_estimator_gradient.py](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning/test/gradients/test_estimator_gradient.py) (`GenericBackendV2`)
5. [test/gradients/test_sampler_gradient.py](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning/test/gradients/test_sampler_gradient.py) (`GenericBackendV2`)
6. [test/neural_networks/test_estimator_qnn.py](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning/test/neural_networks/test_estimator_qnn.py) (`GenericBackendV2(noise_info=False, seed=123)`, `default_shots=1e3`)
7. [test/neural_networks/test_sampler_qnn.py](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning/test/neural_networks/test_sampler_qnn.py) (`shots=`, `default_shots=128`, `GenericBackendV2`, `StatevectorSampler`)
8. Plus shot-only tests without `GenericBackendV2` in [test/kernels/test_fidelity_statevector_kernel.py](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning/test/kernels/test_fidelity_statevector_kernel.py) (`shots=10`, `shots=1`) and [test/primitives/test_sampler.py](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning/test/primitives/test_sampler.py) (`shots=256, seed=123`).

---

## 5. Unit Tests vs. Integration Tests in Qiskit Machine Learning

In Qiskit Machine Learning, tests are not organized into separate `unit/` and `integration/` folders; instead, the directory hierarchy mirrors the library's architectural stack, forming a **three-tier testing pyramid** where oracle design and tolerance strictness evolve cleanly across layers:

### Tier 1: Unit Tests (Primitives, Circuits, State Fidelities, Gradients, Optimizers, Datasets, Utils)
- **Directories:** `circuit/`, `primitives/`, `state_fidelities/`, `gradients/`, `optimizers/`, `datasets/`, `utils/`.
- **Scope:** Isolated components tested on minimal 1- to 4-qubit circuits, single Pauli observables, or closed-form classical functions.
- **Characteristics:**
  - `circuit/` ([test_qnn_circuit.py](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning/test/circuit/test_qnn_circuit.py#L28-L80)): Purely **structural** verification (`num_qubits`, parameter counts, `QuantumCircuit` type, `QiskitMachineLearningError` on mismatched dimensions). Does not simulate or measure gates.
  - `primitives/` ([test_sampler.py](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning/test/primitives/test_sampler.py#L40-L130), [test_estimator.py](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning/test/primitives/test_estimator.py#L31-L91)): Tests exact mode (`atol=1e-12` or `atol=0.0, rtol=0.0`) against analytic expectations (`{"0": 0.5, "1": 0.5}`, $\langle Z \rangle = 0$ on $|+\rangle$, $\langle Z \rangle = -1$ on $|1\rangle$) and `Statevector` probabilities, plus seeded delegation equivalence against `StatevectorSampler`/`StatevectorEstimator`.
  - `state_fidelities/` ([test_compute_uncompute.py](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning/test/state_fidelities/test_compute_uncompute.py#L56-L119)): Very tight tolerances (`atol=1e-16`) comparing compute–uncompute circuit overlaps $|\langle \psi | \phi \rangle|^2$ against exact analytic values (`1.0, 0.5, 0.25, 0.0`) using `QMLSampler()` in exact mode.
  - `gradients/` ([test_estimator_gradient.py](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning/test/gradients/test_estimator_gradient.py#L53-L86)): Compares `ParamShiftEstimatorGradient` and `LinCombEstimatorGradient` against analytic derivatives (e.g., $-1/\sqrt{2}$ with `places=3`), while V2-backend tests with shots relax to `atol=0.1, rtol=0.1` or `places=1`.

### Tier 2: Component & Mid-Level Integration Tests (Kernels, Neural Networks, Connectors)
- **Directories:** `kernels/`, `neural_networks/`, `connectors/`.
- **Scope:** Couples feature maps, ansätze, observables, primitives, transpilers, gradient calculators, and external ML frameworks (`scikit-learn` `SVC`, PyTorch `TorchConnector` autograd).
- **Characteristics:**
  - `neural_networks/` ([test_estimator_qnn.py](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning/test/neural_networks/test_estimator_qnn.py#L179-L262), [test_sampler_qnn.py](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning/test/neural_networks/test_sampler_qnn.py#L224-L545)): Tests forward/backward pass tensor shapes, batching, `interpret` callbacks, `SparsePauliOp` layout application, differential finite-difference gradients (`eps=1e-2`, `places=3`), and physical-to-logical qubit marginalization after transpilation.
  - `kernels/` ([test_fidelity_statevector_kernel.py](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning/test/kernels/test_fidelity_statevector_kernel.py#L91-L160)): Evaluates full $n \times n$ kernel matrices against precomputed constants (`rtol=1e-4, atol=1e-10`), tests artificial shot noise (`shots=10`), verifies positive semi-definiteness (`enforce_psd=True`), and integrates with `sklearn.svm.SVC`.
  - `connectors/`: Bridges QNNs into PyTorch modules (`TorchConnector`), validating forward tensors and backward autograd gradients.

### Tier 3: System / End-to-End Integration Tests (Algorithms & README Smoke Test)
- **Directories:** `algorithms/` (`classifiers/`, `regressors/`, `inference/`), root [test/test_readme_sample.py](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning/test/test_readme_sample.py).
- **Scope:** Full hybrid classical–quantum workflows: dataset creation $\rightarrow$ feature encoding $\rightarrow$ variational circuit + transpilation $\rightarrow$ classical optimizer loop $\rightarrow$ trained prediction/inference.
- **Characteristics:**
  - [test_vqc.py](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning/test/algorithms/classifiers/test_vqc.py#L54-L149): Uses `@idata(itertools.product(...))` over feature maps, ansätze, optimizers (`COBYLA(maxiter=25)`), datasets (`n_samples=6` or `10`, `class_sep=5.0`), and samplers (`SamplerV2` with `default_shots=10000` on `GenericBackendV2`, or exact `QMLSampler`). Oracle shifts from exact numbers to **coarse ML score thresholds** (`self.assertGreater(score, 0.5)`).
  - [test_qbayesian.py](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning/test/algorithms/inference/test_qbayesian.py#L42-L100): Encodes a 3-qubit Bayesian network with `ry`, `cry`, and `mcry` gates and checks rejection-sampled posterior probabilities against exact analytical probabilities using `np.isclose(..., atol=0.04)` and `atol=0.08`.
  - [test_readme_sample.py](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning/test/test_readme_sample.py#L32-L76): Executes the live `README.md` snippet and asserts `Testing accuracy > 0.7`.

---

## 6. Deep-Dive: Testing Functions, Strategies, and Suitability for Quantum Algorithms

This is the analytical core for **Chapter 5 (Discussão Crítica)**. Below we examine each of the **7 testing strategies** observed in Qiskit Machine Learning, with verified code examples and a critical evaluation of how suitable each strategy is for validating quantum algorithms.

### Strategy 1: Exact Equality Assertions (`assertEqual`, `assert_array_equal`, `assert_allclose(atol=0, rtol=0)`)
- **Prevalence:** `299` assertions (`37.2%`), plus `8` zero-tolerance `assert_allclose(..., atol=0.0, rtol=0.0)` calls in [test_estimator.py](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning/test/primitives/test_estimator.py#L43-L90).
- **Observed Uses:**
  1. Structural metadata and shapes: `circuit.num_qubits == 2`, `res.data.shape == (2,)`, `fisher.shape == (1, w, w)`.
  2. Exact analytic mode: `QMLEstimator(default_precision=0.0)` expects exact `[0.0]` and `[-1.0]` with zero standard deviation (`stds == [0.0]`); `QMLSampler()` expects dyadic exact counts `{"0": 1, "1": 1}` for a Hadamard gate ([test_sampler.py#L52-L53](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning/test/primitives/test_sampler.py#L52-L53)).
  3. Seed-locked sampling parity: `QMLSampler(shots=256, seed=123)` vs. `StatevectorSampler(default_shots=256, seed=123)` checks exact count dictionary equality ([test_sampler.py#L123-L130](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning/test/primitives/test_sampler.py#L123-L130)).
- **Suitability Assessment:**
  - *Suitable for:* API contracts, tensor shapes, circuit topology/parameter counts, and zero-shot analytic mode.
  - *Unsuitable for:* Any real or finite-shot quantum execution without identical PRNG state. Even in seeded sampling parity tests, comparing exact counts (`assertEqual`) couples the test to the internal PRNG implementation details rather than verifying the underlying quantum probability distribution.

### Strategy 2: Floating-Point Tolerance / Approximate-Range Assertions (`assert_allclose`, `assertAlmostEqual`, `assert_array_almost_equal`, `np.isclose`)
As you noted in the prompt, because quantum measurements and variational algorithms produce floating-point estimates rather than exact values, tests assert that results fall within an acceptable range. In Qiskit ML (`166` direct calls + `~14` wrapped in `assertTrue`), we observed a **9-order-of-magnitude spectrum of tolerances**:

| Tolerance Level | Representative Files | Execution Regime | What It Tests |
| :--- | :--- | :--- | :--- |
| `atol=1e-16` / `1e-12` | `test_compute_uncompute.py`, `test_sampler.py` | Exact statevector mode (`shots=None`) | Machine-precision fidelity and probability checks |
| `rtol=1e-4, atol=1e-10` | `test_fidelity_statevector_kernel.py`, `test_fidelity_qkernel.py` | Exact statevector mode | Precomputed quantum kernel matrices |
| `places=3`–`6` / `atol=0.01` | `test_estimator_gradient.py`, `test_sampler_qnn.py`, `test_effective_dimension.py`, `optimizers/` | Exact mode / classical optimization | Analytic gradient values, finite differences (`eps=1e-2`), optimizer convergence |
| `atol=0.04`–`0.08` | `test_qbayesian.py` | Sampling / rejection sampling | Posterior probabilities of a 3-qubit Quantum Bayesian Network |
| `atol=0.1, rtol=0.1` / `places=1` | `test_estimator_gradient.py`, `test_sampler_qnn.py` | `GenericBackendV2` with finite shots | Noisy gradient estimates; probability sum $\approx 1.0$ after transpilation |
| `atol=0.3, rtol=0.3` / `delta=0.1` | `TestEstimatorQNNV2` in `test_estimator_qnn.py` | `GenericBackendV2`, `default_shots=1e3`, `seed=123` | Forward/backward QNN passes and parameter binding order |

- **Critical Findings on Suitability & Concrete Defects:**
  1. **Tolerances are ad-hoc, not statistically derived:** For $N = 1000$ shots and a bounded Pauli observable ($\|O\| \le 2$), the standard deviation of the sample mean is at most $\approx 2/\sqrt{1000} \approx 0.063$. Yet `TestEstimatorQNNV2` sets `atol=0.3, rtol=0.3` ([test_estimator_qnn.py#L182](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning/test/neural_networks/test_estimator_qnn.py#L182)) — nearly $\pm 5\sigma$ plus a 30% relative band — without any statistical justification in comments.
  2. **Overly loose tolerance masking the exact regression bug:** In [test_estimator_qnn.py#L551-L553](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning/test/neural_networks/test_estimator_qnn.py#L551-L553), `test_binding_order` explicitly documents that wrong parameter binding produces `0.00613403` instead of the correct `0.00040017`, yet asserts `self.assertAlmostEqual(res[0][0], 0.00040017, delta=0.1)`. Because $|0.00613403 - 0.00040017| = 0.00573 \ll 0.1$, **the assertion would pass even if the bug were reintroduced**.
  3. **API misuse in `assert_array_almost_equal`:** In [test_effective_dimension.py#L175](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning/test/neural_networks/test_effective_dimension.py#L175), the test calls:
     ```python
     np.testing.assert_array_almost_equal(effdim1, effdim2, 0.2)
     ```
     In NumPy, the 3rd positional argument of `assert_array_almost_equal(actual, desired, decimal=6)` is **`decimal` (number of decimal places, where tolerance is $1.5 \times 10^{-\text{decimal}}$)**, *not* `atol`. Passing `0.2` results in an effective tolerance of $1.5 \times 10^{-0.2} \approx 0.9464$ instead of `0.2`! (By contrast, `test_entanglement_concentration.py` passes `places=4` by keyword or uses `abs(a - b) < 0.02`.)
  4. **Silent omission of `rtol`/`atol` defaults:** `16` calls to `assert_array_almost_equal` and `12` calls to `assert_allclose` omit explicit tolerances, silently inheriting NumPy defaults (`decimal=6` or `rtol=1e-7, atol=0`), which works only because the tests run in exact statevector mode or with fixed seeds.

### Strategy 3: Threshold & Inequality Assertions (`assertGreater`, `assertLess`, etc.)
- **Prevalence:** `40` assertions (`5.0%`), concentrated in `algorithms/` (`14`), `optimizers/` (`13`), `datasets/` (`4`), `kernels/` (`4`).
- **Observed Uses:**
  - Classification accuracy: `self.assertGreater(score, 0.5)` or `self.assertGreaterEqual(score, 0.5)` across `test_vqc.py`, `test_neural_network_classifier.py`, `test_fidelity_qkernel.py`, `test_fidelity_statevector_kernel.py`, and `test_fidelity_qkernel_trainer.py`.
  - Regression / readme smoke check: `self.assertGreater(score, 0.5)` in `test_vqr.py` and `test_neural_network_regressor.py`; `self.assertGreater(score, 0.7)` in `test_readme_sample.py`.
  - Optimizer convergence: `self.assertLess(result.fun, -0.95)` (`test_spsa.py`, `test_gradient_descent.py`), `self.assertLess(residual, 1e-8)` (`test_phase_of_matter.py`).
- **Suitability Assessment:**
  - *Strengths:* Prevents flaky CI failures when variational optimizers converge to slightly different local minima across platforms or minor dependency updates.
  - *Weaknesses:* In `test_vqc.py`, the synthetic binary dataset has only `n_samples=6` with huge class separation `class_sep=5.0` ([test_vqc.py#L61-L89](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning/test/algorithms/classifiers/test_vqc.py#L61-L89)). Asserting `score > 0.5` on 6 linearly separable points is barely above random guessing (`0.5`) and verifies that `fit()`/`score()` execute without crashing rather than proving the variational quantum circuit actually learns meaningful decision boundaries.

### Strategy 4: Deterministic Statevector Simulation & Seed-Locking (Architectural Finding)
- **Observation:** Inspection of [qiskit_machine_learning/primitives/sampler.py](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning/qiskit_machine_learning/primitives/sampler.py#L36-L89) and [estimator.py](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning/qiskit_machine_learning/primitives/estimator.py#L46-L89) reveals that Qiskit ML provides its own V2 wrappers (`QMLSampler`, `QMLEstimator`) that default to **exact analytic mode** (`shots=None`, `default_precision=0.0`), computing probabilities and expectations directly from `Statevector` with zero sampling variance.
- Furthermore, `37` test files set `algorithm_globals.random_seed` and `16` set `seed=`. Even when `GenericBackendV2` is used (`7` files), tests explicitly pass `noise_info=False, seed=123`.
- **Suitability Assessment:**
  - *Strengths:* Eliminates stochastic flakiness in CI, keeps runtime fast, and isolates software logic bugs (e.g., parameter binding, shape broadcasting, observable parsing) from hardware sampling variance.
  - *Weaknesses:* Means **most tests do not actually test the stochastic nature of quantum algorithms**. For example, `test_fidelity_statevector_kernel.py#L103-L112` tests `shots=10` by fixing `algorithm_globals.random_seed = 10598` and comparing against one hardcoded matrix `[[1, 0.9, 0.9], [0.4, 1, 1], [0.7, 0.8, 1]]`—testing a single fixed PRNG realization rather than statistical correctness under shot noise.

### Strategy 5: Differential & Equivalence Testing
- **Observed Uses:**
  1. `QMLSampler` vs. `StatevectorSampler` ([test_sampler.py#L123](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning/test/primitives/test_sampler.py#L123)) and `QMLEstimator` vs. `StatevectorEstimator` ([test_estimator.py#L51](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning/test/primitives/test_estimator.py#L51)).
  2. Manually composed feature map + ansatz vs. `qnn_circuit(...)` ([test_estimator_qnn.py#L494-L527](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning/test/neural_networks/test_estimator_qnn.py#L494-L527), [test_sampler_qnn.py#L420-L440](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning/test/neural_networks/test_sampler_qnn.py#L420-L440)).
  3. Analytic parameter-shift gradients vs. central finite differences `(f(x + eps) - f(x - eps)) / (2 * eps)` with `eps=1e-2` ([test_sampler_qnn.py#L293-L306](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning/test/neural_networks/test_sampler_qnn.py#L293-L306)).
  4. `SamplerQNN` vs. `EstimatorQNN` effective dimension ([test_effective_dimension.py#L109-L132](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning/test/neural_networks/test_effective_dimension.py#L109-L132)).
- **Suitability Assessment:** Very strong for detecting refactoring regressions and cross-API inconsistencies without needing closed-form analytical solutions for complex multi-qubit ansätze. Its limitation is shared-ecosystem bias: if an underlying Qiskit primitive or simulator has a bug, both sides of the differential check can agree on the wrong value.

### Strategy 6: Property, Invariant, and Quantum-Phenomenon Testing
- **Observed Uses:**
  1. **Superposition:** `H|0⟩` tested against `{"0": 0.5, "1": 0.5}` and $\langle Z \rangle = 0$ (`test_sampler.py`, `test_estimator.py`).
  2. **Entanglement:**
     - Weak check in `test_sampler.py#L70-L89`: Bell circuit `H(0); CX(0, 1)` checked against `Statevector` probabilities in the computational basis (which, as noted in Section 2.3, cannot distinguish $|\Phi^+\rangle$ from a classical mixture without checking another basis or statevector amplitudes directly).
     - Strong check in [test_entanglement_concentration.py#L29-L122](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning/test/datasets/test_entanglement_concentration.py#L29-L122): Computes **Concentratable Entanglement (CE)** via `partial_trace` over all non-empty qubit subsets and reduced density matrix purity (`1 - sum(purity)/2^n`), verifying that "easy"/"hard" dataset classes yield distinct entanglement levels (`abs(low_ce - target) < 0.02`), and checking statevector norm `1.0` (`places=4`).
  3. **Transpilation & Layout Marginalization Invariant:** [test_sampler_qnn.py#L442-L545](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning/test/neural_networks/test_sampler_qnn.py#L442-L545) transpiles a 2-qubit Bell circuit onto physical qubits `[5, 7]` of an 8-qubit `GenericBackendV2`, runs `SamplerV2` (intentionally avoiding `QMLSampler`, which would mask physical bitstring issues), asserts output dimension `2**2 = 4` (not `2**8`), and checks total probability mass `prob_sum ≈ 1.0` (`places=1`).
  4. **Kernel Positive Semi-Definiteness (PSD):** [test_fidelity_statevector_kernel.py#L114-L136](file:///Users/markids/Programs/tcc-2026/data/qiskit-machine-learning/test/kernels/test_fidelity_statevector_kernel.py#L114-L136) injects synthetic shot noise (`_add_shot_noise = lambda *args, **kwargs: -1`) and verifies that `enforce_psd=True` projects all eigenvalues to $\ge -10^{-10}$.
- **Suitability Assessment:** Highly effective and arguably the **best-designed tests in the repository**, because invariants (unit norm, $\sum p_i = 1$, PSD eigenvalues, symmetry $F(\psi, \phi) = F(\phi, \psi)$) remain valid even when exact values are hard to compute or vary across shots.

### Strategy 7: Contract & Exception Testing (`assertRaises`, `assertWarns`)
- **Prevalence:** `129` assertions (`16.1%`) across `33+` files.
- **Suitability Assessment:** Classical defensive programming practice (invalid qubit counts, mismatched parameter lengths, unsupported inputs). Necessary for library robustness, orthogonal to quantum correctness.

### Summary Suitability Matrix (Ideal for a `ppgsi.frame` in the Monograph)

| Strategy | Share / Presence | Quantum Phenomena Covered | Main Limitations | Suitability for Quantum Algorithms |
| :--- | :--- | :--- | :--- | :--- |
| **Exact Equality** | `37.2%` (`299`) | None under finite shots; exact mode only | Breaks on any unseeded stochastic sampling; couples to PRNG when seeded | **Low** for stochastic outputs; **High** for circuit structure & metadata |
| **Approximate Numeric (Tolerances)** | `20.7%` (`166`) + `~14` wrapped | Finite-shot expectations, fidelities, gradients, posteriors | Ad-hoc tolerances (`0.3`, `delta=0.1`) can mask real bugs; `decimal` misuse (`0.2`) | **Medium–High** if tolerances are statistically derived from shot count $N$ |
| **ML / Convergence Thresholds** | `5.0%` (`40`) | Variational optimization & QML training convergence | `score > 0.5` on tiny datasets tests pipeline liveness, not quantum advantage | **Low–Medium** (needs stronger baselines or multi-seed checks) |
| **Exact Statevector + Seed Locking** | `37` files seeded; exact wrappers default | Superposition, exact interference, deterministic debugging | Completely avoids testing finite-shot variance & hardware noise | **High** for deterministic unit regression; **Insufficient** alone |
| **Differential / Equivalence** | `~10` files | Cross-primitive consistency, finite-diff gradients | Shared-ecosystem bias (not an independent physics oracle) | **High** for integration & refactoring safety |
| **Invariants & Quantum Properties** | Scattered (`~15` checks) | Normalization, symmetry, PSD, transpilation layout, Concentratable Entanglement | Underutilized; Bell test checks only $Z$-basis probabilities | **Very High** (should be expanded across the suite) |
| **Statistical Hypothesis Tests** | **`0.0%` (`0/80` files)** | Full probability distributions under finite shots | Completely absent from Qiskit ML (`chi2`, `KS`, `TVD`, `Hellinger`) | **Essential missing layer** for stochastic validation |

---

## 7. Proposed Guidelines for Testing Quantum Software (Monograph Chapter 6)

Fulfilling **Expected Result #2** of the activities plan, the monograph should propose **7 concrete engineering guidelines** grounded directly in the evidence from Qiskit Machine Learning:

1. **Explicitly Separate Deterministic Exact-Mode Tests from Stochastic Finite-Shot Tests:**  
   Use exact statevector primitives (`QMLSampler(shots=None)`, `QMLEstimator(default_precision=0.0)`) for fast deterministic unit tests of circuit logic and API contracts, and mark a dedicated subset of tests for finite-shot stochastic validation rather than conflating both regimes.
2. **Derive Numeric Tolerances from Shot Statistics Instead of Ad-Hoc Constants:**  
   When testing with $N$ shots, anchor tolerances to theoretical sampling error bounds (e.g., $\pm z \cdot \sigma / \sqrt{N}$ via Hoeffding or normal confidence bounds) rather than arbitrary constants like `atol=0.3` or `delta=0.1`. Always pass `atol`/`rtol` by keyword in `np.testing.assert_allclose` and never pass floats to positional `decimal` in `assert_array_almost_equal` (avoiding bugs like `test_effective_dimension.py:175`).
3. **Adopt Statistical Goodness-of-Fit and Distribution Metrics for Sampler Outputs:**  
   Complement point-wise closeness with formal statistical tests ($\chi^2$ goodness-of-fit, Total Variation Distance, Hellinger distance, or Kullback–Leibler divergence) when validating multi-outcome quantum probability distributions under finite shots.
4. **Verify Entanglement and Phase Coherence Beyond a Single Computational Basis:**  
   Do not rely solely on $Z$-basis bitstring probabilities to validate entangling circuits (such as Bell states). Test measurements in complementary bases ($X$/$Z$), check Bell/CHSH correlators, or—in simulator unit tests—evaluate entanglement measures like purity or Concentratable Entanglement (`partial_trace`), as demonstrated in `test_entanglement_concentration.py`.
5. **Strengthen QML Integration Oracles Beyond Trivial Accuracy Thresholds (`score > 0.5`):**  
   Pair `score > 0.5` smoke checks with stronger invariants: loss decrease across optimization iterations, comparison against a dummy/random baseline, or higher accuracy bounds on fixed-seed benchmarks.
6. **Incorporate Controlled Noise-Model Tests for NISQ Resilience:**  
   Include at least a targeted suite of tests using realistic depolarizing/readout noise models (`GenericBackendV2(noise_info=True)` or `AerSimulator` noise models) to verify error handling, PSD kernel enforcement, and measurement marginalization under ancilla bit flips.
7. **Preserve Layout-Invariance and Transpilation Regression Tests and Document Oracle Provenance:**  
   Adopt `test_sampler_qnn.py`'s `test_postprocess_with_transpiled_layout` pattern (forcing logical qubits to high physical indices `[5, 7]` on a larger backend) whenever circuits undergo transpilation, and explicitly document in docstrings how hardcoded numeric references (`CASE_DATA`) were computed.

---

## 8. Recommended Monograph Blueprint for `documents/monograph/main.typ`

Below is a concrete structure in Portuguese aligned with ABNT NBR 14724 and the `classic-ppgsi` Typst template in [documents/monograph/main.typ](file:///Users/markids/Programs/tcc-2026/documents/monograph/main.typ) (respecting its 3-level heading constraint: `=`, `==`, `===`).

### Suggested Chapter Structure

1. **`= Introdução`**
   - Contextualização da Computação Quântica e QML.
   - Problema de pesquisa (como validar fenômenos quânticos e estocásticos em código real).
   - Objetivos (geral e os 4 específicos do plano de atividades) e organização da monografia.
2. **`= Fundamentação Teórica`**
   - `== Princípios da Computação Quântica e Aprendizado de Máquina Quântico` (superposição, entrelaçamento, medição estocástica, circuitos parametrizados, QNNs e kernels quânticos).
   - `== Desafios do Teste de Software Quântico` (colapso de estado, problema do oráculo quântico, escalabilidade exponencial, ruído e transpilação, contrastes com teste clássico).
   - `== Análise Estática com Árvores de Sintaxe Abstrata (AST)` (`ast` do Python, *Visitor Pattern*, contexto léxico vs. semântico).
3. **`= Metodologia e Desenvolvimento do Analisador Estático`**
   - `== Escopo do Estudo de Caso: Qiskit Machine Learning` (versão/commit `3bdcce7`, 80 arquivos de teste).
   - `== Arquitetura do Analisador Estático Baseado em AST` (evolução de `get-all-tests.py` e `get-all-asserts.py` para o modelo de 5 dimensões, superando os 5 pontos cegos identificados).
   - `== Critérios de Categorização de Testes e Asserções` (pirâmide unitário vs. integração, taxonomia de 7 estratégias).
4. **`= Resultados da Análise do Repositório`**
   - `== Visão Quantitativa Geral da Suíte de Testes` (803 asserções, 69 classes, 407 métodos, uso de `@ddt`, distribuição por diretório).
   - `== Caracterização dos Testes Unitários e de Integração` (camadas de primitivas/circuitos/gradientes até algoritmos `VQC`, `VQR`, `QBayesian`).
   - `== Mecanismos de Controle de Estocasticidade e Regimes de Execução` (`QMLSampler`/`QMLEstimator` exatos vs. `GenericBackendV2` com `shots` e `random_seed`).
5. **`= Discussão Crítica e Adequação das Estratégias de Teste`**
   - `== Adequação de Asserções Exatas e Aproximadas (Tolerâncias Numéricas)` (análise da faixa `1e-16` a `0.3`, casos reais de defeito em `test_effective_dimension.py:175` e `test_estimator_qnn.py:553`).
   - `== Validação de Fenômenos Quânticos: Superposição, Entrelaçamento e Ruído` (estado de Bell na base $Z$ vs. Concentratable Entanglement; ausência de `NoiseModel` e testes estatísticos $\chi^2$/KS/TVD).
   - `== Limitações dos Testes de Integração em QML` (`score > 0.5` em datasets sintéticos triviais; regressão exemplar de transpilação em `test_sampler_qnn.py`).
6. **`= Diretrizes Propostas para Testes de Programas Quânticos`**
   - Apresentação formal das 7 diretrizes (Seção 7 deste relatório) em formato prescritivo para engenheiros de software quântico.
7. **`= Conclusão`**
   - Síntese das contribuições, limitações do estudo (análise estática sem mutação ou execução dinâmica de toda a suíte) e trabalhos futuros (execução de testes de mutação como QMutPy e implementação automatizada das regras em linters/CI).

### Mapping to Typst Visual Elements Already Configured in `main.typ`

| Typst Component in `main.typ` | Planned Content |
| :--- | :--- |
| `ppgsi.cetz.canvas` | 1) Pipeline do analisador estático (`Código Python -> ast.parse -> NodeVisitor -> Extração em 5 dimensões -> Classificação`); 2) Pirâmide de testes do Qiskit ML (Unitário $\rightarrow$ Componente $\rightarrow$ Sistema). |
| `ppgsi.lq.diagram` (`lilaq`) | 1) Gráfico de barras com a distribuição das 803 asserções por categoria (`37.2%` exata, `20.7%` aproximada, etc.); 2) Distribuição por subdiretório (`gradients` vs. `circuit` vs. `algorithms`); 3) Espectro logarítmico das tolerâncias observadas (`1e-16` até `0.3`). |
| `ppgsi.table` | 1) Métricas gerais do repositório; 2) Matriz completa de categorias de asserção por subdiretório (12 linhas); 3) Tabela de presença de indicadores quânticos/estatísticos (`random_seed`, `shots`, `0/80` testes estatísticos). |
| `ppgsi.frame` | 1) Quadro-síntese de adequação das 7 estratégias de teste; 2) Quadro-resumo das 7 diretrizes propostas. |
| `ppgsi.code` (`codly`) | 1) Trecho do `NodeVisitor` em Python `ast`; 2) Caso de `test_effective_dimension.py:175` (`decimal=0.2`); 3) Caso de `test_estimator_qnn.py:553` (`delta=0.1`); 4) Trecho do teste de regressão de layout transpilado (`test_sampler_qnn.py:472-545`). |
| `acronyms` (`glossy`) | Expandir para incluir: `QML`, `AST`, `QNN`, `VQC`, `VQR`, `QSVC`, `PSD`, `NISQ`, `DDT`, `API`, `SVM`, `ABNT`, `USP`, `EACH`, `SPSA`, `COBYLA`. |
