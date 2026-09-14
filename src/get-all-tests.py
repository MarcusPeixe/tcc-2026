import ast

def get_all_tests(file_path):
    with open(file_path, "r") as source:
        tree = ast.parse(source.read())
    return [
        node.name
        for node in ast.walk(tree)
        if isinstance(node, ast.FunctionDef) and node.name.startswith("test_")
    ]

if __name__ == "__main__":
    path = "data/qiskit-machine-learning/test/algorithms/classifiers/test_fidelity_quantum_kernel_pegasos_qsvc.py"
    print(get_all_tests(path))
