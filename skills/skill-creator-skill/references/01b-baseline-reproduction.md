# Establish the Baseline

Establish what happens before the candidate change, then decide whether intervention has demonstrated value. For creation, use no candidate Skill. For modification, use the exact current Skill at its accepted baseline revision.

## Find a Reproducible Surface

Ask whether the issue is repeatable, intermittent, or known only from a preserved sample. Obtain the smallest exact request, input artifacts, relevant context, and observable claimed failure.

A general complaint is not a reproducible case. A supplied sample is useful when the input and output or trace are complete enough to support a later comparison. When reproduction is unsafe, unavailable, or disproportionately expensive, retain the supplied sample and state the limitation instead of manufacturing certainty.

## Run Without the Candidate

When safe and useful:

1. Choose a small trial count before seeing results.
2. For creation, use a fresh subagent or independent session without the proposed Skill.
3. For modification, load the exact current Skill. Use its Git revision as identity when available; do not copy its complete tree solely to freeze it.
4. Supply the normal request and task-local artifacts without suspected causes, expected corrections, or later verdicts.
5. Keep model, tools, and material conditions representative and note meaningful differences.
6. Preserve the request, output, trace, or user judgment only when it supports reproduction or later comparison.

Classify the result as `reproduced`, `reproducible-sample`, `not-reproduced`, `inconclusive`, or `blocked`, and state the material coverage limits. Do not keep sampling until the desired failure appears.

Later candidate tests must use materially equivalent conditions. If equivalence is impossible, report the comparison as incomparable rather than weakening acceptance after seeing the result.
