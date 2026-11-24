#!/bin/bash
# Hidden grader = the dataset's strict grader (FAIL_TO_PASS tests).
mkdir -p /logs/verifier
cd /workspace/numpy-financial
cat > test_fail_to_pass.py <<'PYTEST'
import pytest
import json
import os
import sys
import importlib.util

try:
    import tomllib as tomli
except ImportError:
    import tomli

def test_asv_config_exists():
    """Check that asv.conf.json exists."""
    assert os.path.exists("asv.conf.json"), "asv.conf.json missing"

def test_asv_config_contains_version():
    """Check that asv.conf.json contains version key."""
    with open("asv.conf.json", "r") as f:
        content = f.read()
    # The config may have comments; we just check that it contains the version field.
    assert '"version"' in content, "version field missing"
    # Optionally check that version is 1
    assert '"version": 1' in content or '"version":1' in content

def test_benchmarks_dir_exists():
    """Check that benchmarks/ directory exists."""
    assert os.path.isdir("benchmarks"), "benchmarks directory missing"

def test_benchmarks_py_exists_and_importable():
    """Check that benchmarks/benchmarks.py exists and can be imported."""
    bench_path = os.path.join("benchmarks", "benchmarks.py")
    assert os.path.exists(bench_path), "benchmarks/benchmarks.py missing"
    # Try to import it as a module
    spec = importlib.util.spec_from_file_location("benchmarks", bench_path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    # Check that expected classes are present
    assert hasattr(module, "Npv1DCashflow")
    assert hasattr(module, "Npv2DCashflows")

def test_pyproject_contains_asv_dependency():
    """Check that pyproject.toml includes asv in bench group."""
    with open("pyproject.toml", "rb") as f:
        data = tomli.load(f)
    # Check that tool.poetry.group.bench.dependencies exists and contains asv
    assert "tool" in data
    assert "poetry" in data["tool"]
    assert "group" in data["tool"]["poetry"]
    assert "bench" in data["tool"]["poetry"]["group"]
    assert "dependencies" in data["tool"]["poetry"]["group"]["bench"]
    assert "asv" in data["tool"]["poetry"]["group"]["bench"]["dependencies"]

if __name__ == "__main__":
    sys.exit(pytest.main(["-v", __file__]))
PYTEST
python -m pytest -q 'test_fail_to_pass.py::test_asv_config_exists' 'test_fail_to_pass.py::test_asv_config_contains_version' 'test_fail_to_pass.py::test_benchmarks_dir_exists' 'test_fail_to_pass.py::test_benchmarks_py_exists_and_importable' 'test_fail_to_pass.py::test_pyproject_contains_asv_dependency' > /logs/verifier/pytest.txt 2>&1
if [ $? -eq 0 ]; then echo 1 > /logs/verifier/reward.txt; else echo 0 > /logs/verifier/reward.txt; fi
tail -5 /logs/verifier/pytest.txt
