#!/bin/bash
# Hidden grader = the dataset's strict grader (FAIL_TO_PASS tests).
mkdir -p /logs/verifier
cd /workspace/truststore
cat > test_fail_to_pass.py <<'PYTEST'
import pytest
import sys
import ssl
from unittest import mock

import truststore


def test_get_unverified_chain_bytes_exists():
    """Test that the internal helper exists and is callable."""
    # This import will raise ImportError on parent commit
    from truststore._api import _get_unverified_chain_bytes
    assert callable(_get_unverified_chain_bytes)


def test_get_unverified_chain_bytes_pre313():
    """Test _get_unverified_chain_bytes for Python <3.13."""
    # Skip if we're on 3.13+ because the behavior differs
    if sys.version_info >= (3, 13):
        pytest.skip("Test only for Python <3.13")
    # We need an SSLObject with get_unverified_chain returning _ssl.Certificate objects
    # This is tricky to create without a real handshake.
    # Instead, we can mock sslobj and _ssl.Certificate.
    import _ssl
    # Create a dummy certificate bytes
    cert_der = b"fake cert"
    # Mock a certificate with public_bytes method
    mock_cert = mock.Mock()
    mock_cert.public_bytes.return_value = cert_der
    mock_sslobj = mock.Mock()
    mock_sslobj.get_unverified_chain.return_value = [mock_cert]
    from truststore._api import _get_unverified_chain_bytes
    result = _get_unverified_chain_bytes(mock_sslobj)
    assert result == [cert_der]
    mock_cert.public_bytes.assert_called_once_with(_ssl.ENCODING_DER)


def test_get_unverified_chain_bytes_313():
    """Test _get_unverified_chain_bytes for Python >=3.13."""
    # Skip if not 3.13+
    if sys.version_info < (3, 13):
        pytest.skip("Test only for Python >=3.13")
    # In 3.13, get_unverified_chain returns list[bytes]
    cert_der = b"fake cert"
    mock_sslobj = mock.Mock()
    mock_sslobj.get_unverified_chain.return_value = [cert_der]
    from truststore._api import _get_unverified_chain_bytes
    result = _get_unverified_chain_bytes(mock_sslobj)
    assert result == [cert_der]


def test_verify_peercerts_with_mocked_313():
    """Test that _verify_peercerts works when Python version is mocked to 3.13."""
    # This test simulates the bug that would occur on parent commit.
    # We mock sys.version_info to (3,13) and see if verification succeeds.
    # We'll use a real SSLContext and a mock SSLObject that returns bytes.
    # Since we can't easily create a real SSLObject, we'll mock the internal call.
    # Instead, we can test via the public API by creating an SSLContext and
    # connecting to a local HTTPS server (trustme). However, that's already covered.
    # We'll directly test _verify_peercerts with a mock.
    cert_der = b"fake cert"
    mock_sslobj = mock.Mock()
    mock_sslobj.get_unverified_chain.return_value = [cert_der]
    mock_ctx = mock.Mock()
    with mock.patch("sys.version_info", (3, 13, 0)):
        # This import will use the version check inside the module.
        # Since we're patching after import, the module's top-level if statement
        # has already executed. We need to reload the module.
        import importlib
        import truststore._api
        importlib.reload(truststore._api)
        from truststore._api import _verify_peercerts
        # Mock the _verify_peercerts_impl to not raise
        with mock.patch("truststore._api._verify_peercerts_impl") as mock_impl:
            _verify_peercerts(mock_sslobj, server_hostname="example.com")
            mock_impl.assert_called_once_with(
                mock_sslobj.context, [cert_der], server_hostname="example.com"
            )
        importlib.reload(truststore._api)  # restore


def test_sslcontext_works_with_trustme_on_313(httpserver, trustme_ca):
    """Test that SSLContext works with trustme when Python 3.13 is simulated."""
    # This test uses the existing fixtures but mocks version to 3.13.
    # On parent commit, this will raise AttributeError.
    # On new commit, it should pass.
    with mock.patch("sys.version_info", (3, 13, 0)):
        # Reload module to pick up mocked version
        import importlib
        import truststore._api
        importlib.reload(truststore._api)
        import truststore
        importlib.reload(truststore)
        # Now create SSLContext and configure trust
        ctx = truststore.SSLContext(ssl.PROTOCOL_TLS_CLIENT)
        trustme_ca.configure_trust(ctx)
        httpserver.expect_request("/", method="GET").respond_with_json({})
        import urllib3
        with urllib3.PoolManager(ssl_context=ctx) as http:
            resp = http.request("GET", httpserver.url_for("/"))
        assert resp.status == 200
        # Reload back to original
        importlib.reload(truststore._api)
        importlib.reload(truststore)


if __name__ == "__main__":
    sys.exit(pytest.main(["-v", __file__]))
PYTEST
python -m pytest -q 'test_fail_to_pass.py::test_get_unverified_chain_bytes_exists' 'test_fail_to_pass.py::test_get_unverified_chain_bytes_pre313' > /logs/verifier/pytest.txt 2>&1
if [ $? -eq 0 ]; then echo 1 > /logs/verifier/reward.txt; else echo 0 > /logs/verifier/reward.txt; fi
tail -5 /logs/verifier/pytest.txt
