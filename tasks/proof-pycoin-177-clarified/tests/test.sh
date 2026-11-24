#!/bin/bash
# Hidden grader = the dataset's strict grader (FAIL_TO_PASS tests).
mkdir -p /logs/verifier
cd /workspace/pycoin
cat > test_fail_to_pass.py <<'PYTEST'
import pytest
import os
import sys
import ctypes.util
import platform
from unittest.mock import patch, MagicMock, call

def create_mock_library():
    """Create a mock ctypes library with required attributes."""
    mock_lib = MagicMock()
    # Add functions that bignum_type_for_library expects
    mock_lib.BN_mpi2bn = MagicMock()
    mock_lib.BN_clear_free = MagicMock()
    # Add functions that set_api expects (they will be set later)
    mock_lib.BN_init = MagicMock()
    mock_lib.BN_new = MagicMock()
    mock_lib.BN_set_word = MagicMock()
    mock_lib.BN_bin2bn = MagicMock()
    mock_lib.BN_mod_inverse = MagicMock()
    mock_lib.BN_CTX_new = MagicMock()
    mock_lib.BN_CTX_free = MagicMock()
    mock_lib.EC_GROUP_new_by_curve_name = MagicMock()
    mock_lib.EC_POINT_new = MagicMock()
    mock_lib.EC_POINT_free = MagicMock()
    mock_lib.EC_POINT_set_affine_coordinates_GFp = MagicMock()
    mock_lib.EC_POINT_get_affine_coordinates_GFp = MagicMock()
    mock_lib.EC_POINT_mul = MagicMock()
    # BignumType will be set by load_library
    return mock_lib

def import_library_with_mocks(platform_system, platform_arch=None, find_library_result=None):
    """Import pycoin.ecdsa.native.library with given mocks."""
    with patch.dict(os.environ, {'PYCOIN_NATIVE': 'openssl'}):
        with patch('platform.system', return_value=platform_system):
            if platform_arch:
                with patch('platform.architecture', return_value=platform_arch):
                    with patch('ctypes.util.find_library') as mock_find:
                        with patch('ctypes.CDLL') as mock_cdll:
                            mock_lib = create_mock_library()
                            mock_cdll.return_value = mock_lib
                            if callable(find_library_result):
                                mock_find.side_effect = find_library_result
                            else:
                                mock_find.return_value = find_library_result
                            # Remove module from sys.modules to force fresh import
                            sys.modules.pop('pycoin.ecdsa.native.library', None)
                            import pycoin.ecdsa.native.library as lib_module
                            return lib_module, mock_find, mock_cdll
            else:
                with patch('ctypes.util.find_library') as mock_find:
                    with patch('ctypes.CDLL') as mock_cdll:
                        mock_lib = create_mock_library()
                        mock_cdll.return_value = mock_lib
                        if callable(find_library_result):
                            mock_find.side_effect = find_library_result
                        else:
                            mock_find.return_value = find_library_result
                        sys.modules.pop('pycoin.ecdsa.native.library', None)
                        import pycoin.ecdsa.native.library as lib_module
                        return lib_module, mock_find, mock_cdll

def test_load_library_darwin():
    """Test that library loads on macOS with the fix."""
    lib_module, mock_find, _ = import_library_with_mocks(
        'Darwin',
        find_library_result=lambda lib: '/usr/lib/libSystem.B.dylib' if lib == 'System' else None
    )
    # Ensure find_library was called with 'System' at least once
    assert any(call('System') == c for c in mock_find.call_args_list)
    # Ensure find_library was not called with 'crypto'
    assert not any(call('crypto') == c for c in mock_find.call_args_list)
    # Ensure library loaded
    assert lib_module.NATIVE_LIBRARY is not None
    # Ensure fast_mul and inverse_mod are set
    assert hasattr(lib_module.NATIVE_LIBRARY, 'fast_mul')
    assert hasattr(lib_module.NATIVE_LIBRARY, 'inverse_mod')

def test_load_library_windows_64bit():
    """Test that library loads on Windows 64-bit."""
    lib_module, mock_find, _ = import_library_with_mocks(
        'Windows',
        platform_arch=('64bit', ''),
        find_library_result=lambda lib: 'libeay64.dll' if lib == 'libeay64' else None
    )
    assert any(call('libeay64') == c for c in mock_find.call_args_list)
    assert not any(call('crypto') == c for c in mock_find.call_args_list)
    assert lib_module.NATIVE_LIBRARY is not None
    assert hasattr(lib_module.NATIVE_LIBRARY, 'fast_mul')
    assert hasattr(lib_module.NATIVE_LIBRARY, 'inverse_mod')

def test_load_library_windows_32bit():
    """Test that library loads on Windows 32-bit."""
    lib_module, mock_find, _ = import_library_with_mocks(
        'Windows',
        platform_arch=('32bit', ''),
        find_library_result=lambda lib: 'libeay32.dll' if lib == 'libeay32' else None
    )
    assert any(call('libeay32') == c for c in mock_find.call_args_list)
    assert not any(call('crypto') == c for c in mock_find.call_args_list)
    assert lib_module.NATIVE_LIBRARY is not None
    assert hasattr(lib_module.NATIVE_LIBRARY, 'fast_mul')
    assert hasattr(lib_module.NATIVE_LIBRARY, 'inverse_mod')

if __name__ == "__main__":
    sys.exit(pytest.main(["-v", __file__]))
PYTEST
python -m pytest -q 'test_fail_to_pass.py::test_load_library_darwin' 'test_fail_to_pass.py::test_load_library_windows_64bit' 'test_fail_to_pass.py::test_load_library_windows_32bit' > /logs/verifier/pytest.txt 2>&1
if [ $? -eq 0 ]; then echo 1 > /logs/verifier/reward.txt; else echo 0 > /logs/verifier/reward.txt; fi
tail -5 /logs/verifier/pytest.txt
