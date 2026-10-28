import ast
import pathlib


class TestCollector(ast.NodeVisitor):
  def __init__(self):
    self.tests: list[ast.FunctionDef] = []

  def visit_FunctionDef(self, node: ast.FunctionDef):
    if node.name.startswith("test_"):
      self.tests.append(node)


def get_all_tests(dir_path: pathlib.Path):
  visitor = TestCollector()

  for path in dir_path.glob("*/**/*.py"):
    with open(path, "r") as source:
      tree = ast.parse(source.read())
    visitor.visit(tree)

  return visitor.tests


if __name__ == "__main__":
  dir_path = "data/qiskit-machine-learning/test/"
  tests = get_all_tests(pathlib.Path(dir_path))

  for test in tests:
    print(test.name)
    # print(ast.unparse(test))
  print(f"# of tests: {len(tests)}")

