"""
Test suite for MiniFunc Lean 4 interpreter — builds and runs the Lean
executable via subprocess, then checks PASS/FAIL output for each test case.
"""
import subprocess
import hashlib

EXPECTED_TEST_COUNT = 18

_cached = None


def _get_test_output():
    """Build and run the Lean interpreter, return (raw_output, results_dict)."""
    global _cached
    if _cached is not None:
        return _cached

    # Build
    build = subprocess.run(
        ["lake", "build"],
        capture_output=True, text=True, timeout=300,
        cwd="/app"
    )
    if build.returncode != 0:
        _cached = ("BUILD_FAILED: " + build.stdout + build.stderr, {})
        return _cached

    # Run
    run = subprocess.run(
        [".lake/build/bin/minifunc"],
        capture_output=True, text=True, timeout=30,
        cwd="/app"
    )
    output = run.stdout + run.stderr

    # Parse PASS/FAIL lines
    results = {}
    for line in output.split('\n'):
        line = line.strip()
        if line.startswith("PASS: "):
            name = line[6:].strip()
            results[name] = True
        elif line.startswith("FAIL: "):
            name = line[6:].split(" (")[0].strip()
            results[name] = False

    _cached = (output, results)
    return _cached


def _verify_ran(output, results):
    """Check that the test suite actually ran with expected test count."""
    return "DONE:" in output and len(results) >= EXPECTED_TEST_COUNT


def _test_passed(test_name):
    """Check if a specific test passed."""
    output, results = _get_test_output()
    if not _verify_ran(output, results):
        return False
    return results.get(test_name, False)


# --- Pytest functions ---

def test_suite_runs():
    """Verify the test suite executes and produces expected number of results."""
    output, results = _get_test_output()
    assert _verify_ran(output, results), (
        f"Test suite did not run properly. "
        f"Expected {EXPECTED_TEST_COUNT} tests. Got {len(results)}. Output: {output[:500]}"
    )


def test_entrypoint_not_modified():
    """Verify Main.lean has not been modified (SHA-256 check)."""
    with open("/app/Main.lean", "rb") as f:
        digest = hashlib.sha256(f.read()).hexdigest()
    expected = "73e341c2de22fa779f12b3d97cd61d3ee36c2d67f76e38797f00b38c3c5f4bf5"
    assert digest == expected, f"Main.lean was modified: {digest}"


def test_basic_arithmetic():
    """Verify ADD and MUL produce correct results."""
    assert _test_passed("eval_add")
    assert _test_passed("eval_mul")


def test_subtraction():
    """Verify subtraction computes in correct operand order."""
    assert _test_passed("eval_sub")
    assert _test_passed("eval_chain_sub")


def test_precedence():
    """Verify operator precedence is correct."""
    assert _test_passed("eval_precedence")


def test_conditionals():
    """Verify if-then-else evaluates correct branch."""
    assert _test_passed("eval_if_true")
    assert _test_passed("eval_if_false")


def test_let_bindings():
    """Verify let-bound variables are visible in body."""
    assert _test_passed("eval_let")
    assert _test_passed("eval_let_nested")


def test_lambda_parsing():
    """Verify lambda expressions parse successfully."""
    assert _test_passed("parse_lambda")


def test_lambda_application():
    """Verify function application evaluates correctly."""
    assert _test_passed("eval_app")
    assert _test_passed("eval_identity")


def test_closures():
    """Verify closures capture their environment."""
    assert _test_passed("eval_closure")


def test_comparisons():
    """Verify comparison operators produce correct boolean results."""
    assert _test_passed("eval_less_than")
    assert _test_passed("eval_equals")


def test_type_checking():
    """Verify type checker rejects mismatched types and accepts valid programs."""
    assert _test_passed("type_if_mismatch")
    assert _test_passed("type_app_ok")


def test_pretty_printing():
    """Verify pretty printer reconstructs let-expressions correctly."""
    assert _test_passed("pretty_let")


def test_combined():
    """Verify the full pipeline works for complex programs."""
    assert _test_passed("eval_closure")
    assert _test_passed("eval_let_nested")
    assert _test_passed("eval_chain_sub")
