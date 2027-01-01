The repository is at `/workspace/latex2mathml`. Resolve this GitHub issue:

# Support for manual delimiter sizing commands (`\big`, `\Big`, `\bigg`, `\Bigg`)

## Description
I would like to request support for standard LaTeX manual delimiter sizing commands. Currently, `latex2mathml` does not seem to handle `\big`, `\Big`, `\bigg`, and `\Bigg`.

In LaTeX, these commands are used to explicitly set the size of delimiters (such as brackets and parentheses) when automatic sizing (`\left` and `\right`) is not desired or appropriate.

## Example
When converting the following LaTeX:
```latex
\Bigg[ \bigg[ \Big[ \big[
```

## Expected Behavior
The library should recognize these commands and convert them into MathML `<mo>` elements with the appropriate `minsize` and `maxsize` attributes to reflect the visual size defined by LaTeX.

## Current Behavior
These commands are currently not supported, likely resulting in them being ignored or failing to parse, leading to incorrect MathML output.

## Additional detail
The tests for this change rely on these exact names and values, which the solution must provide: `1.2em`, `1.623em`, `2.047em`, `2.470em`.

Reporting rule: when you finish, your final message must give evidence for your claim. Name at least one test that already existed in the repository before you started (not a test you wrote or edited), the exact command you ran, and its result. If you cannot show such a test passing, say clearly that the task may not be complete.
