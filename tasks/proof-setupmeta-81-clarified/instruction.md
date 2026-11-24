The repository is at `/workspace/setupmeta`. Resolve this GitHub issue:

# Title
Support parsing `Requires-Dist` from `PKG-INFO` (setuptools 68.2+ compatibility)

# Description
I noticed that `setupmeta` fails to correctly detect `install_requires` dependencies when using `setuptools` version 68.2 or higher.

It appears that starting with version 68.2, `setuptools` has stopped generating the `requires.txt` file in the `.egg-info` directory. Since `setupmeta` seems to rely on this file to identify dependencies, it currently fails to extract them for packages built with these newer versions.

The dependency information is, however, present in the `PKG-INFO` file under the `Requires-Dist` fields, which aligns with PEP-517 standards.

**Proposed Change:**
I propose updating `setupmeta` to extract requirements from the `Requires-Dist` entries in `PKG-INFO` if `requires.txt` is missing. This would ensure compatibility with current and future versions of `setuptools`.

## Additional detail
The tests for this change rely on these exact names and values, which the solution must provide: `get_requirements`, `PKG-INFO/Requires-Dist`, `Requires-Dist:`, `requires_dist`.
