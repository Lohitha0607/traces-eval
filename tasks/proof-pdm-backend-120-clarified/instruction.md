The repository is at `/workspace/pdm-backend`. Resolve this GitHub issue:

# Update PEP 639 implementation to match the latest specification

## Description
I noticed that the current implementation of PEP 639 (License Metadata) in the backend appears to be out of sync with the latest changes in the specification. There are two main areas where the behavior differs from the current draft:

1.  **`license` field in `pyproject.toml`**:
    Currently, the validator enforces that the `license` field must be a table (containing `text` or `file`), and it relies on a separate `license-expression` field for SPDX expressions.
    According to the latest spec, the `license` field should now support being a string directly, which serves as the license expression. Consequently, the separate `license-expression` field is no longer the standard approach.

2.  **License directory in Wheels**:
    When building a wheel, the backend currently copies license files into a directory named `license_files` inside the `.dist-info` directory.
    The specification has changed this requirement; license files should now be placed in a directory named `licenses` within `.dist-info`.

I propose updating the metadata validation and wheel building logic to reflect these changes.

## Additional detail
The tests for this change rely on these exact names and values, which the solution must provide: `'license' is missing`, `value`.
