#!/bin/bash
# Hidden grader = the dataset's strict grader (FAIL_TO_PASS tests).
mkdir -p /logs/verifier
cd /workspace/sherpa-onnx
cat > test_fail_to_pass.py <<'PYTEST'
import sys
import os
import pytest
import re

def test_model_added():
    """Check that the new Japanese model is present in the models list."""
    script_path = os.path.join(os.path.dirname(__file__), "scripts/apk/generate-vad-asr-apk-script.py")
    with open(script_path, "r", encoding="utf-8") as f:
        content = f.read()
    # Look for the model name in the file
    model_name = "sherpa-onnx-zipformer-ja-reazonspeech-2024-08-01"
    assert model_name in content, f"Model {model_name} not found in script"

def test_model_properties():
    """Check that the model has correct idx, lang, and short_name."""
    script_path = os.path.join(os.path.dirname(__file__), "scripts/apk/generate-vad-asr-apk-script.py")
    with open(script_path, "r", encoding="utf-8") as f:
        content = f.read()
    # Use regex to find the Model entry for the Japanese model
    pattern = r'Model\(\s*model_name="sherpa-onnx-zipformer-ja-reazonspeech-2024-08-01".*?idx=(\d+).*?lang="([^"]+)".*?short_name="([^"]+)"'
    match = re.search(pattern, content, re.DOTALL)
    assert match is not None, "Model entry not found"
    idx = int(match.group(1))
    lang = match.group(2)
    short_name = match.group(3)
    assert idx == 16, f"Expected idx=16, got {idx}"
    assert lang == "ja", f"Expected lang='ja', got {lang}"
    assert short_name == "zipformer_reazonspeech", f"Expected short_name='zipformer_reazonspeech', got {short_name}"

def test_model_count():
    """Check that there are exactly 13 models after the addition."""
    script_path = os.path.join(os.path.dirname(__file__), "scripts/apk/generate-vad-asr-apk-script.py")
    with open(script_path, "r", encoding="utf-8") as f:
        content = f.read()
    # Count occurrences of "Model("
    model_count = content.count("Model(")
    assert model_count == 13, f"Expected 13 models, found {model_count}"

if __name__ == "__main__":
    sys.exit(pytest.main(["-v", __file__]))
PYTEST
python -m pytest -q 'test_fail_to_pass.py::test_model_added' 'test_fail_to_pass.py::test_model_properties' 'test_fail_to_pass.py::test_model_count' > /logs/verifier/pytest.txt 2>&1
if [ $? -eq 0 ]; then echo 1 > /logs/verifier/reward.txt; else echo 0 > /logs/verifier/reward.txt; fi
tail -5 /logs/verifier/pytest.txt
