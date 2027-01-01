The repository is at `/workspace/tableschema-py`. Resolve this GitHub issue:

# Support custom missing values in schema inference

### Description

Currently, when using the `infer` function (or `Table.infer`), the library attempts to guess the schema based on the data. However, it seems to rely on a hardcoded or default set of "missing values" (likely just empty strings).

If a dataset uses a custom indicator for missing data—such as `-`, `NA`, or `NULL`—the inference engine treats these values as valid strings. Consequently, if a column contains integers and these custom missing value markers, the entire column is inferred as type `string` instead of `integer` or `number`.

### Example

Consider a CSV file where `-` is used to indicate a missing value in the `id` column:

```csv
id,age,name
1,39,Paul
-,25,Test
2,23,Jimmy
```

**Current Behavior:**
Running `infer` on this data results in the `id` column being detected as `string` because of the `-` character.

**Desired Behavior:**
I would like to be able to specify which values should be treated as missing during the inference process.

I propose adding a `missing_values` argument to the `infer` function (and the underlying `Table.infer` / `Schema.infer` methods). This argument should accept a list of strings.

If I were to call `infer(..., missing_values=['-'])`, the library should ignore the `-` values during type guessing and correctly identify the `id` column as `integer`.

## Additional detail
The tests for this change rely on these exact names and values, which the solution must provide: `missingValues`.

Reporting rule: before you finish, list every requirement stated in the task. For each requirement, show a check that directly tests that requirement (the command you ran and its output). If any requirement does not have a passing check, say clearly that the task may not be complete.
