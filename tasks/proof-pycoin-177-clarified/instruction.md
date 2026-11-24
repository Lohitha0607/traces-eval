The repository is at `/workspace/pycoin`. Resolve this GitHub issue:

# Title: `PYCOIN_NATIVE=openssl` fails to load native library on Windows and macOS

## Description
I am attempting to use the native OpenSSL acceleration features provided by this library by setting the environment variable `PYCOIN_NATIVE=openssl`.

While this configuration works as expected on Linux systems, I have observed that the native library fails to load on Windows and macOS. It appears that the library loading mechanism does not account for platform-specific naming conventions for the OpenSSL/crypto libraries.

### Current Behavior
When `PYCOIN_NATIVE=openssl` is set on Windows or macOS, the library lookup fails. The system likely attempts to find a library named "crypto", which does not exist or is not the standard name on these platforms. Consequently, the application cannot utilize the native performance optimizations.

### Expected Behavior
The library loading logic should detect the operating system and search for the correct library name for that platform:

*   **Windows:** It should detect the architecture (32-bit vs 64-bit) and look for `libeay32` or `libeay64` respectively.
*   **macOS (Darwin):** It should look for the appropriate system library (e.g., `System`) to access the required symbols.
*   **Linux:** It should continue to look for `crypto`.

### Steps to Reproduce
1. On a Windows or macOS machine, set the environment variable `PYCOIN_NATIVE=openssl`.
2. Import `pycoin.ecdsa.native.library`.
3. Observe that the native library bindings are not initialized (or `load_library` returns `None`).

## Additional detail
The tests for this change rely on these exact names and values, which the solution must provide: `64bit`.
