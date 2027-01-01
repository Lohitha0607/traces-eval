#!/bin/bash
# Hidden grader = the dataset's strict grader (FAIL_TO_PASS tests).
mkdir -p /logs/verifier
cd /workspace/latex2mathml
git checkout d2efbf0969d24c08c6203de63f3b84bb0a55a232 -- tests/test_converter.py 2>/dev/null || { mkdir -p $(dirname tests/test_converter.py) && curl -fsSL https://raw.githubusercontent.com/roniemartinez/latex2mathml/d2efbf0969d24c08c6203de63f3b84bb0a55a232/tests/test_converter.py -o tests/test_converter.py; }
python -m pytest -q 'tests/test_converter.py::test_converter[big]' > /logs/verifier/pytest.txt 2>&1
if [ $? -eq 0 ]; then echo 1 > /logs/verifier/reward.txt; else echo 0 > /logs/verifier/reward.txt; fi
tail -5 /logs/verifier/pytest.txt
