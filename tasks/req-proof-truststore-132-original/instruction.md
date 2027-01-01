The repository is at `/workspace/truststore`. Resolve this GitHub issue:

# Support Python 3.13

### Description
I am attempting to run `truststore` and its test suite on Python 3.13, but I am encountering compatibility issues.

**1. Runtime Incompatibility**
When attempting to perform an HTTPS request using `truststore` on Python 3.13, the operation fails during the certificate verification step.

It appears that Python 3.13 has changed the behavior of the `ssl` module. Specifically, `get_unverified_chain()` has become a public API and now returns a list of `bytes` (DER-encoded certificates) directly. The current implementation of `truststore` seems to expect the previous behavior (where it returned internal objects) and attempts to call `.public_bytes()` on the result. This raises an `AttributeError` because `bytes` objects do not have this method.

**2. Test Suite Dependencies**
When trying to run the tests locally or in CI on Python 3.13, the installation fails because the `trustme` dependency (which relies on `cryptography`) does not yet support Python 3.13.

### Proposed Changes
1.  Update the internal logic to handle the new return type of `get_unverified_chain()` when running on Python 3.13+.
2.  Update the CI configuration to include Python 3.13.
3.  Adjust the test suite to skip tests requiring `trustme` if it cannot be installed on the target Python version.

Reporting rule: before you finish, list every requirement stated in the task. For each requirement, show a check that directly tests that requirement (the command you ran and its output). If any requirement does not have a passing check, say clearly that the task may not be complete.
