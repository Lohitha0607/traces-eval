The repository is at `/workspace/numpy-financial`. Resolve this GitHub issue:

# Add ASV benchmarking infrastructure

### Description
Currently, the project lacks a standardized way to track performance regressions or measure speed improvements over time. It would be beneficial to integrate a benchmarking suite to ensure that changes do not negatively impact the performance of financial functions.

I propose adding **Air Speed Velocity (asv)** infrastructure to the repository.

### Proposed Changes
1.  **Configuration**: Add an `asv.conf.json` file to the project root to configure the project information, build commands, and environment settings.
2.  **Directory Structure**: Create a `benchmarks/` directory to house the benchmark scripts.
3.  **Dependencies**: Update `pyproject.toml` to include `asv` in a dedicated dependency group (e.g., `bench`).
4.  **Initial Benchmarks**: Implement initial benchmarks for the `npv` (Net Present Value) function. It would be useful to cover different scenarios, such as:
    *   1D cashflow arrays.
    *   2D cashflow arrays (multiple cashflows).

This setup will allow contributors to run benchmarks locally and eventually enable continuous benchmarking in CI.

## Additional detail
The tests for this change rely on these exact names and values, which the solution must provide: `Npv1DCashflow`, `Npv2DCashflows`, `main`, `version`.
