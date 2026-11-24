#!/bin/bash
# Hidden grader = the dataset's strict grader (FAIL_TO_PASS tests).
mkdir -p /logs/verifier
cd /workspace/pdm-backend
git checkout aa7aecb8815740d7b6090e1ecfc0174b850330c0 -- tests/test_api.py tests/test_metadata.py tests/test_validator.py 2>/dev/null || { mkdir -p $(dirname tests/test_api.py) && curl -fsSL https://raw.githubusercontent.com/pdm-project/pdm-backend/aa7aecb8815740d7b6090e1ecfc0174b850330c0/tests/test_api.py -o tests/test_api.py && mkdir -p $(dirname tests/test_metadata.py) && curl -fsSL https://raw.githubusercontent.com/pdm-project/pdm-backend/aa7aecb8815740d7b6090e1ecfc0174b850330c0/tests/test_metadata.py -o tests/test_metadata.py && mkdir -p $(dirname tests/test_validator.py) && curl -fsSL https://raw.githubusercontent.com/pdm-project/pdm-backend/aa7aecb8815740d7b6090e1ecfc0174b850330c0/tests/test_validator.py -o tests/test_validator.py; }
python -m pytest -q 'tests/test_api.py::test_build_single_module' 'tests/test_api.py::test_build_editable' 'tests/test_metadata.py::test_missing_license_expression_warning' 'tests/test_metadata.py::test_default_license_files' 'tests/test_validator.py::test_validate_success[data3]' 'tests/test_validator.py::test_validate_success[data4]' > /logs/verifier/pytest.txt 2>&1
if [ $? -eq 0 ]; then echo 1 > /logs/verifier/reward.txt; else echo 0 > /logs/verifier/reward.txt; fi
tail -5 /logs/verifier/pytest.txt
