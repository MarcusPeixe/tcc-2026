import ast
import pathlib
import unittest
from collections.abc import Callable
from typing import Any
import re


class TestCollector(ast.NodeVisitor):
  def __init__(self):
    self.context_stack: list[tuple[str, ast.AST]] = []
    self.all_asserts: set[str] = set()

  def run_in_context(self, context_type: str, node: ast.AST):
    self.context_stack.append((context_type, node))
    self.generic_visit(node)
    assert self.context_stack.pop()[0] == context_type

  def find_innermost_context(self, context_type: str):
    for context_type_, node in reversed(self.context_stack):
      if context_type_ == context_type:
        return node
    raise RuntimeError(f"No context of type {context_type} found")

  def visit_ClassDef(self, node: ast.ClassDef):
    if node.name.startswith("Test"):
      print(f"- class `{node.name}`")
      self.run_in_context("class", node)

  def visit_FunctionDef(self, node: ast.FunctionDef):
    if node.name.startswith("test_"):
      print(f"  - method `{node.name}`")
      self.run_in_context("function", node)

  def visit_Call(self, node: ast.Call):
    match node.func:
      case ast.Attribute(
        value=ast.Name(id='self'),
        attr=assertion
      ) if assertion.startswith("assert"):
        print(f"    - **{assertion}** (`{ast.unparse(node)}`)")
        self.all_asserts.add(assertion)
      case _:
        pass


def get_all_tests(dir_path: pathlib.Path):
  visitor = TestCollector()

  for path in dir_path.glob("*/**/*.py"):
    with open(path, "r") as source:
      tree = ast.parse(source.read())
    visitor.visit(tree)

  return visitor.all_asserts


def strip_indentation(doc: str) -> str:
  all_matches: list[str] = []
  for line in doc.splitlines():
    match = re.match(r" +", line.rstrip())
    if match:
      all_matches.append(match.group(0))
  lengths = [len(match) for match in all_matches]
  min_length = min(lengths) if lengths else 0
  return "\n".join(line.removeprefix(" " * min_length) for line in doc.splitlines())


if __name__ == "__main__":
  dir_path = "data/qiskit-machine-learning/test/"

  print("# Tests")
  print()

  all_asserts = get_all_tests(pathlib.Path(dir_path))

  print()
  print("# Assertion functions")
  print()

  for assert_name in sorted(all_asserts):
    f: Callable[..., Any] = getattr(unittest.TestCase, assert_name)
    doc = f.__doc__ or "(no doc comment found)"
    doc = strip_indentation(doc)
    print()
    print(f"## {assert_name}")
    print()
    print(doc)
