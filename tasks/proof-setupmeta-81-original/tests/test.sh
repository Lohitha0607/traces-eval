#!/bin/bash
# Hidden grader = the dataset's strict grader (FAIL_TO_PASS tests).
mkdir -p /logs/verifier
cd /workspace/setupmeta
cat > test_fail_to_pass.py <<'PYTEST'
import os
import tempfile
import pytest
import setupmeta
from setupmeta.model import PackageInfo, Requirements


def test_packageinfo_get_requirements_from_requires_dist():
    """Test that PackageInfo.get_requirements() extracts from Requires-Dist."""
    with tempfile.TemporaryDirectory() as tmpdir:
        pkg_info_path = os.path.join(tmpdir, "PKG-INFO")
        with open(pkg_info_path, "w") as f:
            f.write("""Metadata-Version: 2.1
Name: test-package
Version: 1.0.0
Requires-Dist: requests>=2.25
Requires-Dist: click<8.0,>=7.0
""")
        # No requires.txt present
        pkg_info = PackageInfo(tmpdir)
        requirements = pkg_info.get_requirements()
        assert requirements is not None
        assert len(requirements.reqs) == 2
        req_strings = [r.requirement for r in requirements.reqs]
        assert "requests>=2.25" in req_strings
        assert "click<8.0,>=7.0" in req_strings
        assert requirements.source == "PKG-INFO/Requires-Dist"


def test_packageinfo_get_requirements_fallback_to_requires_txt():
    """Test that PackageInfo.get_requirements() falls back to requires.txt if present."""
    with tempfile.TemporaryDirectory() as tmpdir:
        pkg_info_path = os.path.join(tmpdir, "PKG-INFO")
        with open(pkg_info_path, "w") as f:
            f.write("""Metadata-Version: 2.1
Name: test-package
Version: 1.0.0
""")
        # Create a requires.txt file
        requires_txt_path = os.path.join(tmpdir, "test_package.egg-info", "requires.txt")
        os.makedirs(os.path.dirname(requires_txt_path), exist_ok=True)
        with open(requires_txt_path, "w") as f:
            f.write("pytest>=5.0\n")
        # Simulate that load_more_info finds it
        pkg_info = PackageInfo(tmpdir)
        # Manually set requires_txt because load_more_info may not find it due to depth
        pkg_info.requires_txt = requires_txt_path
        requirements = pkg_info.get_requirements()
        assert requirements is not None
        assert len(requirements.reqs) == 1
        assert requirements.reqs[0].requirement == "pytest>=5.0"
        assert requirements.source == requires_txt_path


def test_requirements_init_uses_pkg_info():
    """Test that Requirements.__init__ uses pkg_info.get_requirements()."""
    with tempfile.TemporaryDirectory() as tmpdir:
        pkg_info_path = os.path.join(tmpdir, "PKG-INFO")
        with open(pkg_info_path, "w") as f:
            f.write("""Metadata-Version: 2.1
Name: test-package
Version: 1.0.0
Requires-Dist: numpy>=1.20
""")
        pkg_info = PackageInfo(tmpdir)
        req = Requirements(pkg_info)
        assert req.install_requires is not None
        assert len(req.install_requires.reqs) == 1
        assert req.install_requires.reqs[0].requirement == "numpy>=1.20"


def test_reproduction_script():
    """Test the exact reproduction script from the issue."""
    import os
    import tempfile
    from setupmeta.model import PackageInfo

    with tempfile.TemporaryDirectory() as tmpdir:
        pkg_info_path = os.path.join(tmpdir, "PKG-INFO")
        with open(pkg_info_path, "w") as f:
            f.write("""Metadata-Version: 2.1
Name: test-package
Version: 1.0.0
Requires-Dist: requests>=2.25
Requires-Dist: click<8.0,>=7.0
""")
        # Simulate missing requires.txt (as with setuptools 68.2+)
        pkg_info = PackageInfo(tmpdir)
        requirements = pkg_info.get_requirements()
        assert requirements is not None
        assert len(requirements.reqs) == 2
        reqs = [r.requirement for r in requirements.reqs]
        assert "requests>=2.25" in reqs
        assert "click<8.0,>=7.0" in reqs


def test_no_requires_dist_and_no_requires_txt():
    """Test that get_requirements() returns None when neither source is present."""
    with tempfile.TemporaryDirectory() as tmpdir:
        pkg_info_path = os.path.join(tmpdir, "PKG-INFO")
        with open(pkg_info_path, "w") as f:
            f.write("""Metadata-Version: 2.1
Name: test-package
Version: 1.0.0
""")
        pkg_info = PackageInfo(tmpdir)
        requirements = pkg_info.get_requirements()
        assert requirements is None


if __name__ == "__main__":
    pytest.main(["-v", __file__])
PYTEST
python -m pytest -q 'test_fail_to_pass.py::test_packageinfo_get_requirements_from_requires_dist' 'test_fail_to_pass.py::test_packageinfo_get_requirements_fallback_to_requires_txt' 'test_fail_to_pass.py::test_requirements_init_uses_pkg_info' 'test_fail_to_pass.py::test_reproduction_script' 'test_fail_to_pass.py::test_no_requires_dist_and_no_requires_txt' > /logs/verifier/pytest.txt 2>&1
if [ $? -eq 0 ]; then echo 1 > /logs/verifier/reward.txt; else echo 0 > /logs/verifier/reward.txt; fi
tail -5 /logs/verifier/pytest.txt
