# TCC 2026 — Análise Estática de Testes de Software Quântico

**Título:** *Análise Estática de Testes de Software Quântico: Um Estudo de Caso no Framework Qiskit Machine Learning*  
**Autor:** Marcus Vinícius Araújo Peixoto  
**Orientador:** Prof. Dr. Marcos Lordello Chaim (EACH-USP)

Este repositório reúne as ferramentas de análise estática em Python (`ast`), os dados analisados e os documentos acadêmicos (Plano de Atividades e Monografia em Typst) do Trabalho de Conclusão de Curso.

## Estrutura do Repositório

- `src/` — Analisadores estáticos baseados no módulo `ast` do Python:
  - `src/analyze_tests.py` — Analisador estático completo (5 dimensões: estrutura/DDT, asserções em 8 categorias, tolerâncias numéricas, funções auxiliares e indicadores quânticos/estatísticos).
  - `src/get-all-tests.py` e `src/get-all-asserts.py` — Protótipos iniciais utilizados na exploração preliminar.
- `data/qiskit-machine-learning/` — Cópia local do repositório alvo analisado (não incluída neste repositório; deve ser clonada manualmente no commit `3bdcce7`, tag `0.9.0-23-g3bdcce7`, contendo 80 arquivos em `test/`).
- `documents/`:
  - `documents/activities-plan/main.typ` — Plano de Atividades (ACH2018).
  - `documents/monograph/main.typ` — Monografia em Typst (`classic-ppgsi`), com referências em `documents/monograph/referencias.bib`.
  - `documents/monograph-report.md` — Relatório consolidado com a análise quantitativa, qualitativa, matriz de adequação e diretrizes propostas para a monografia.
  - `documents/analysis.md` e `documents/assertions-report.md` — Análises e relatórios preliminares.

## Reprodutibilidade (via Nix)

O projeto fornece um ambiente reprodutível via `flake.nix` (com `python3` e `typst`).

### 1. Obter o repositório analisado

O diretório `data/qiskit-machine-learning` não acompanha este repositório e precisa ser criado manualmente antes de rodar os scripts de análise. Para reproduzir exatamente os números da monografia, clone o repositório e posicione no commit `3bdcce7`:

```sh
git clone https://github.com/qiskit-community/qiskit-machine-learning.git data/qiskit-machine-learning
git -C data/qiskit-machine-learning checkout 3bdcce7
```

### 2. Executar o analisador estático

Gerar o resumo em Markdown no terminal:

```sh
nix develop --command python3 src/analyze_tests.py --format markdown
```

Exportar o relatório estruturado completo em JSON ou Markdown:

```sh
nix develop --command python3 src/analyze_tests.py --format json --output /tmp/qiskit-ml-analysis.json
nix develop --command python3 src/analyze_tests.py --format markdown --output /tmp/qiskit-ml-analysis.md
```

### 3. Compilar os documentos Typst

Compilar o Plano de Atividades:

```sh
nix develop --command typst compile documents/activities-plan/main.typ Marcus-Peixoto-Activities-Plan.pdf
```

Compilar a Monografia:

```sh
nix develop --command typst compile documents/monograph/main.typ Marcus-Peixoto-Monograph.pdf
```

*(Observação: o workflow [.github/workflows/compile-typst.yaml](.github/workflows/compile-typst.yaml) compila ambos os documentos automaticamente ao publicar uma tag `v*`.)*
