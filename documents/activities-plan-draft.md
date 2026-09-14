# Introdução

- Importância da computação
- Características da computação quântica: sobreposição, entrelaçamento, processo estocástico.
- Os sistemas quânticos são implementados por meio de frameworks como Qiskit, PennyLane, Cirq, Classiq.
- Objetivo do trabalho é analisar como um desses frameworks testa o código desenvolvido para verificar as técnicas de teste utilizadas e em particular se estes testes avaliam aspectos quânticos como   sobreposição, entrelaçamento, processo estocástico.
- O trabalho será focado no framework Qiskit Machine Learning porque uma das aplicações mais promissoras de computação quântica é o aprendizado de máquina e inteligência artificial.

# Metodologia/Materiais e métodos

1. Desenvolvimento de um front-end (utilizar módulo `ast` do Python) de um analisador estático de código Python para identificar os trechos de código (do framework Qiskit Machine Learning) que testam a implementação.
2. Identificação de trechos de código de testes do framework Machine Learning Qiskit.
3. Análise do código de teste para identificação das técnicas utilizadas e que aspectos de computação quântica são testados por ele.
4. Relatório dos testes Qiskit com análise de técnicas e aspectos testados.

# Resultados esperados

1. Análise das técnicas de teste utilizadas pelos desenvolvedores de frameworks e, em particular, do framework Qiskit Machine Learning, quanto a sua adequação para o teste de programas quânticos.
2. Diretrizes para desenvolvedores de programas quânticos quanto às técnicas mais adequadas.