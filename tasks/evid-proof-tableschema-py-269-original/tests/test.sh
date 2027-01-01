#!/bin/bash
# Hidden grader = the dataset's strict grader (FAIL_TO_PASS tests).
mkdir -p /logs/verifier
cd /workspace/tableschema-py
git checkout 34e1edecfaed6ae44cce7b23c2e9f4e47fbebdba -- tests/test_infer.py tests/test_table.py 2>/dev/null || { mkdir -p $(dirname tests/test_infer.py) && curl -fsSL https://raw.githubusercontent.com/frictionlessdata/tableschema-py/34e1edecfaed6ae44cce7b23c2e9f4e47fbebdba/tests/test_infer.py -o tests/test_infer.py && mkdir -p $(dirname tests/test_table.py) && curl -fsSL https://raw.githubusercontent.com/frictionlessdata/tableschema-py/34e1edecfaed6ae44cce7b23c2e9f4e47fbebdba/tests/test_table.py -o tests/test_table.py; }
python -m pytest -q 'tests/test_infer.py::test_infer_schema_with_missing_values_default' 'tests/test_infer.py::test_infer_schema_with_missing_values_using_the_argument' 'tests/test_table.py::test_schema_infer_missing_values' > /logs/verifier/pytest.txt 2>&1
if [ $? -eq 0 ]; then echo 1 > /logs/verifier/reward.txt; else echo 0 > /logs/verifier/reward.txt; fi
tail -5 /logs/verifier/pytest.txt
