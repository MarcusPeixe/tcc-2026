"""AST-based static analyzer for quantum software test suites.

Extracts structural, assertion, tolerance, and quantum execution-regime
metadata from Python test suites (specifically targeting Qiskit Machine
Learning) without executing the tests.
"""

from __future__ import annotations

import argparse
import ast
import collections
import dataclasses
import json
import pathlib
import subprocess
import sys
from typing import Any

QUANTUM_PATTERNS: tuple[str, ...] = (
    "random_seed",
    "seed=",
    "shots=",
    "default_shots",
    "StatevectorSampler",
    "StatevectorEstimator",
    "QMLSampler",
    "QMLEstimator",
    "GenericBackendV2",
    "AerSimulator",
    "BasicSimulator",
    "Statevector",
    "NoiseModel",
    "chisquare",
    "kstest",
    "scipy.stats",
    "pvalue",
    "p_value",
    "kl_div",
    "wasserstein",
    "hellinger",
    "tvd",
    "fidelity",
    "transpile",
    "generate_preset_pass_manager",
    "SparsePauliOp",
    "TorchConnector",
    "QuantumCircuit",
    "ParameterVector",
    "Parameter(",
)

EXACT_EQUALITY_FUNCS = {
    "self.assertEqual",
    "np.testing.assert_array_equal",
    "np.testing.assert_equal",
    "self.assertListEqual",
    "self.assertDictEqual",
    "self.assertNotEqual",
}

APPROXIMATE_NUMERIC_FUNCS = {
    "np.testing.assert_allclose",
    "assert_allclose",
    "self.assertAlmostEqual",
    "np.testing.assert_array_almost_equal",
    "np.testing.assert_almost_equal",
}

EXCEPTION_WARNING_FUNCS = {
    "self.assertRaises",
    "self.assertWarns",
    "self.fail",
}

STRUCTURAL_TYPE_FUNCS = {
    "self.assertIsInstance",
    "self.assertIsNone",
    "self.assertIsNotNone",
    "self.assertIn",
    "self.assertRegex",
}

THRESHOLD_INEQUALITY_FUNCS = {
    "self.assertGreater",
    "self.assertLess",
    "self.assertGreaterEqual",
    "self.assertLessEqual",
}

BOOLEAN_FUNCS = {
    "self.assertTrue",
    "self.assertFalse",
    "bare:assert",
}

NUMERIC_TOKENS = ("allclose", "isclose", "<", ">", "abs(")
TOLERANCE_KWARGS = ("atol", "rtol", "delta", "places", "decimal")
DDT_DECORATORS = ("data", "idata", "file_data", "unpack")


@dataclasses.dataclass
class AssertionRecord:
    """Single assertion statement or call extracted by the AST visitor."""

    file: str
    subdir: str
    line: int
    enclosing_func: str
    in_test_method: bool
    func_name: str
    category: str
    code: str
    tolerances: dict[str, str]
    suspicious_decimal: str | None = None


def resolve_call_name(node: ast.Call) -> str | None:
    """Return a normalized dotted call name for an ``ast.Call`` node."""
    if isinstance(node.func, ast.Attribute):
        if isinstance(node.func.value, ast.Name):
            raw = f"{node.func.value.id}.{node.func.attr}"
        elif isinstance(node.func.value, ast.Attribute):
            raw = f"{ast.unparse(node.func.value)}.{node.func.attr}"
        else:
            raw = f"?.{node.func.attr}"
    elif isinstance(node.func, ast.Name):
        raw = node.func.id
    else:
        return None
    return raw.replace("numpy.testing.", "np.testing.")


def categorize_assertion(func_name: str, code: str) -> str:
    """Map an assertion call/statement to one of eight analytical categories."""
    if func_name in EXACT_EQUALITY_FUNCS:
        return "exact_equality"
    if func_name in APPROXIMATE_NUMERIC_FUNCS:
        return "approximate_numeric"
    if func_name in EXCEPTION_WARNING_FUNCS:
        return "exception_warning"
    if func_name in STRUCTURAL_TYPE_FUNCS:
        return "structural_type_membership"
    if func_name in THRESHOLD_INEQUALITY_FUNCS:
        return "threshold_inequality"
    if func_name in BOOLEAN_FUNCS:
        if any(token in code for token in NUMERIC_TOKENS):
            return "boolean_numeric_check"
        return "boolean_general"
    return "mock_or_other"


def extract_tolerances(node: ast.Call, func_name: str) -> tuple[dict[str, str], str | None]:
    """Extract tolerance keyword/positional arguments and flag non-int decimals."""
    tolerances: dict[str, str] = {
        kw.arg: ast.unparse(kw.value)
        for kw in node.keywords
        if kw.arg in TOLERANCE_KWARGS
    }
    suspicious: str | None = None

    if len(node.args) >= 3:
        pos_val = node.args[2]
        pos_src = ast.unparse(pos_val)
        if func_name == "self.assertAlmostEqual" and "places" not in tolerances and "delta" not in tolerances:
            tolerances["pos_places"] = pos_src
        elif func_name in (
            "np.testing.assert_array_almost_equal",
            "np.testing.assert_almost_equal",
        ) and "decimal" not in tolerances:
            tolerances["pos_decimal"] = pos_src
            if isinstance(pos_val, ast.Constant) and isinstance(pos_val.value, float):
                suspicious = (
                    f"Non-integer positional decimal={pos_src} passed to {func_name}; "
                    f"effective tolerance is 1.5 * 10^(-{pos_src})"
                )

    if "decimal" in tolerances:
        dec_val = tolerances["decimal"]
        try:
            if float(dec_val) != int(float(dec_val)):
                suspicious = f"Non-integer keyword decimal={dec_val} passed to {func_name}"
        except ValueError:
            pass

    return tolerances, suspicious


class SuiteVisitor(ast.NodeVisitor):
    """Single-pass AST visitor tracking class/function context without double counting."""

    def __init__(self, rel_path: str) -> None:
        self.rel_path = rel_path
        self.subdir = rel_path.split("/")[0] if "/" in rel_path else "(root)"
        self.class_stack: list[str] = []
        self.func_stack: list[str] = []
        self.test_classes: int = 0
        self.ddt_classes: int = 0
        self.test_methods: int = 0
        self.ddt_methods: int = 0
        self.helper_funcs_with_asserts: set[str] = set()
        self.assertions: list[AssertionRecord] = []

    def visit_ClassDef(self, node: ast.ClassDef) -> None:
        is_test_cls = node.name.startswith("Test") or any(
            "TestCase" in ast.unparse(base) for base in node.bases
        )
        if is_test_cls:
            self.test_classes += 1
            if any("ddt" in ast.unparse(dec) for dec in node.decorator_list):
                self.ddt_classes += 1
        self.class_stack.append(node.name)
        self.generic_visit(node)
        self.class_stack.pop()

    def visit_FunctionDef(self, node: ast.FunctionDef | ast.AsyncFunctionDef) -> None:
        if node.name.startswith("test_"):
            self.test_methods += 1
            if any(
                any(tag in ast.unparse(dec) for tag in DDT_DECORATORS)
                for dec in node.decorator_list
            ):
                self.ddt_methods += 1
        self.func_stack.append(node.name)
        self.generic_visit(node)
        self.func_stack.pop()

    visit_AsyncFunctionDef = visit_FunctionDef

    def _enclosing_func(self) -> str:
        return self.func_stack[-1] if self.func_stack else "<module>"

    def _in_test_method(self) -> bool:
        return any(fn.startswith("test_") for fn in self.func_stack)

    def _record_helper_if_applicable(self) -> None:
        if self.func_stack and not self._in_test_method():
            qual = ".".join((*self.class_stack, self.func_stack[-1]))
            self.helper_funcs_with_asserts.add(f"{self.rel_path}::{qual}")

    def visit_Assert(self, node: ast.Assert) -> None:
        code = ast.unparse(node)
        category = categorize_assertion("bare:assert", code)
        self._record_helper_if_applicable()
        self.assertions.append(
            AssertionRecord(
                file=self.rel_path,
                subdir=self.subdir,
                line=node.lineno,
                enclosing_func=self._enclosing_func(),
                in_test_method=self._in_test_method(),
                func_name="bare:assert",
                category=category,
                code=code,
                tolerances={},
            )
        )
        self.generic_visit(node)

    def visit_Call(self, node: ast.Call) -> None:
        func_name = resolve_call_name(node)
        if func_name:
            leaf = func_name.split(".")[-1]
            if leaf.startswith("assert") or leaf == "fail":
                code = ast.unparse(node)
                category = categorize_assertion(func_name, code)
                tolerances, suspicious = extract_tolerances(node, func_name)
                self._record_helper_if_applicable()
                self.assertions.append(
                    AssertionRecord(
                        file=self.rel_path,
                        subdir=self.subdir,
                        line=node.lineno,
                        enclosing_func=self._enclosing_func(),
                        in_test_method=self._in_test_method(),
                        func_name=func_name,
                        category=category,
                        code=code,
                        tolerances=tolerances,
                        suspicious_decimal=suspicious,
                    )
                )
        self.generic_visit(node)


def get_git_metadata(target_dir: pathlib.Path) -> dict[str, str]:
    """Retrieve git commit and describe tag for the target repository if available."""
    try:
        commit = subprocess.check_output(
            ["git", "-C", str(target_dir), "rev-parse", "--short", "HEAD"],
            text=True,
            stderr=subprocess.DEVNULL,
        ).strip()
        describe = subprocess.check_output(
            ["git", "-C", str(target_dir), "describe", "--tags", "--always"],
            text=True,
            stderr=subprocess.DEVNULL,
        ).strip()
        return {"commit": commit, "describe": describe}
    except (subprocess.SubprocessError, OSError):
        return {"commit": "unknown", "describe": "unknown"}


def analyze_suite(target_dir: pathlib.Path) -> dict[str, Any]:
    """Run the full 5-dimension AST analysis across all Python files under ``target_dir``."""
    py_files = sorted(target_dir.rglob("*.py"))

    total_classes = 0
    ddt_classes = 0
    total_methods = 0
    ddt_methods = 0
    helper_funcs: set[str] = set()
    all_assertions: list[AssertionRecord] = []
    files_by_subdir: collections.Counter[str] = collections.Counter()
    pattern_files: dict[str, list[str]] = {pat: [] for pat in QUANTUM_PATTERNS}

    for path in py_files:
        rel = path.relative_to(target_dir).as_posix()
        subdir = rel.split("/")[0] if "/" in rel else "(root)"
        files_by_subdir[subdir] += 1

        source = path.read_text(encoding="utf-8")
        tree = ast.parse(source, filename=rel)
        visitor = SuiteVisitor(rel)
        visitor.visit(tree)

        total_classes += visitor.test_classes
        ddt_classes += visitor.ddt_classes
        total_methods += visitor.test_methods
        ddt_methods += visitor.ddt_methods
        helper_funcs.update(visitor.helper_funcs_with_asserts)
        all_assertions.extend(visitor.assertions)

        for pat in QUANTUM_PATTERNS:
            if pat in source:
                pattern_files[pat].append(rel)

    category_counts = collections.Counter(a.category for a in all_assertions)
    func_counts = collections.Counter(a.func_name for a in all_assertions)
    subdir_categories: dict[str, dict[str, int]] = collections.defaultdict(
        lambda: collections.Counter()
    )
    for rec in all_assertions:
        subdir_categories[rec.subdir][rec.category] += 1

    tolerance_calls = [
        dataclasses.asdict(a)
        for a in all_assertions
        if a.tolerances
    ]
    suspicious_calls = [
        dataclasses.asdict(a)
        for a in all_assertions
        if a.suspicious_decimal is not None
    ]

    return {
        "target_dir": str(target_dir),
        "git": get_git_metadata(target_dir),
        "summary": {
            "total_files": len(py_files),
            "test_classes": total_classes,
            "ddt_classes": ddt_classes,
            "test_methods": total_methods,
            "ddt_methods": ddt_methods,
            "helper_functions_with_asserts": len(helper_funcs),
            "total_assertions": len(all_assertions),
            "assertions_in_test_methods": sum(1 for a in all_assertions if a.in_test_method),
            "assertions_in_helpers": sum(1 for a in all_assertions if not a.in_test_method),
            "assertions_with_explicit_tolerances": len(tolerance_calls),
        },
        "files_by_subdir": dict(files_by_subdir.most_common()),
        "assertion_categories": dict(category_counts.most_common()),
        "assertion_functions": dict(func_counts.most_common()),
        "by_subdir_categories": {
            sd: dict(counts) for sd, counts in sorted(subdir_categories.items())
        },
        "pattern_presence": {
            pat: {"file_count": len(files), "files": files}
            for pat, files in pattern_files.items()
        },
        "helper_functions": sorted(helper_funcs),
        "suspicious_tolerances": suspicious_calls,
        "assertions": [dataclasses.asdict(a) for a in all_assertions],
    }


def render_markdown(report: dict[str, Any]) -> str:
    """Format the analysis dictionary as a concise Markdown summary report."""
    s = report["summary"]
    git_info = report["git"]
    lines: list[str] = [
        "# Qiskit Machine Learning Static Test Analysis Report",
        "",
        f"- **Target directory:** `{report['target_dir']}`",
        f"- **Git revision:** `{git_info['commit']}` (`{git_info['describe']}`)",
        "",
        "## Global Summary",
        "",
        "| Metric | Value |",
        "| :--- | ---: |",
        f"| Python test files | {s['total_files']} |",
        f"| Test classes (`ddt` decorated) | {s['test_classes']} ({s['ddt_classes']}) |",
        f"| Test methods (`ddt` parametrized) | {s['test_methods']} ({s['ddt_methods']}) |",
        f"| Helper functions containing assertions | {s['helper_functions_with_asserts']} |",
        f"| Total assertions | {s['total_assertions']} |",
        f"| Assertions inside `test_*` methods | {s['assertions_in_test_methods']} |",
        f"| Assertions inside helper functions | {s['assertions_in_helpers']} |",
        f"| Assertions with explicit tolerances | {s['assertions_with_explicit_tolerances']} |",
        "",
        "## Assertion Categories",
        "",
        "| Category | Count | Share |",
        "| :--- | ---: | ---: |",
    ]
    total = max(s["total_assertions"], 1)
    for cat, count in report["assertion_categories"].items():
        lines.append(f"| `{cat}` | {count} | {100.0 * count / total:.1f}% |")

    lines.extend([
        "",
        "## Breakdown by Subdirectory",
        "",
        "| Subdirectory | Files | Total | Approx | Threshold | Exact | Exc/Warn | Struct | Bool Num | Bool Gen | Mock |",
        "| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |",
    ])
    for subdir, counts in report["by_subdir_categories"].items():
        file_n = report["files_by_subdir"].get(subdir, 0)
        tot = sum(counts.values())
        lines.append(
            f"| `{subdir}` | {file_n} | {tot} | "
            f"{counts.get('approximate_numeric', 0)} | "
            f"{counts.get('threshold_inequality', 0)} | "
            f"{counts.get('exact_equality', 0)} | "
            f"{counts.get('exception_warning', 0)} | "
            f"{counts.get('structural_type_membership', 0)} | "
            f"{counts.get('boolean_numeric_check', 0)} | "
            f"{counts.get('boolean_general', 0)} | "
            f"{counts.get('mock_or_other', 0)} |"
        )

    lines.extend([
        "",
        "## Quantum & Statistical Execution Indicators",
        "",
        "| Pattern | Files |",
        "| :--- | ---: |",
    ])
    for pat, info in report["pattern_presence"].items():
        lines.append(f"| `{pat}` | {info['file_count']} |")

    lines.extend([
        "",
        "## Flagged Tolerance Anomalies",
        "",
    ])
    if report["suspicious_tolerances"]:
        for item in report["suspicious_tolerances"]:
            lines.append(
                f"- `{item['file']}:{item['line']}` (`{item['enclosing_func']}`): "
                f"{item['suspicious_decimal']} — `{item['code']}`"
            )
    else:
        lines.append("- None detected.")

    return "\n".join(lines) + "\n"


def parse_args(argv: list[str] | None = None) -> argparse.Namespace:
    """Parse CLI arguments."""
    parser = argparse.ArgumentParser(
        description="Static AST analyzer for Python quantum software test suites."
    )
    parser.add_argument(
        "--target",
        type=pathlib.Path,
        default=pathlib.Path("data/qiskit-machine-learning/test"),
        help="Path to the test directory to analyze.",
    )
    parser.add_argument(
        "--format",
        choices=("markdown", "json"),
        default="markdown",
        help="Output format (markdown or json).",
    )
    parser.add_argument(
        "--output",
        type=pathlib.Path,
        default=None,
        help="Optional output file path; writes to stdout if omitted.",
    )
    return parser.parse_args(argv)


def main(argv: list[str] | None = None) -> int:
    """CLI entrypoint."""
    args = parse_args(argv)
    if not args.target.is_dir():
        print(f"Error: target directory not found: {args.target}", file=sys.stderr)
        return 1

    report = analyze_suite(args.target)
    rendered = (
        json.dumps(report, indent=2) + "\n"
        if args.format == "json"
        else render_markdown(report)
    )

    if args.output is not None:
        args.output.parent.mkdir(parents=True, exist_ok=True)
        args.output.write_text(rendered, encoding="utf-8")
    else:
        sys.stdout.write(rendered)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
