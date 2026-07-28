---
name: <skill-name>
description: Use when <a repeatable deterministic operation is required for the supported inputs or outputs>
---

# <Skill Title>

<State the reproducible operation this Skill owns.>

## Script Contract

- Entry point: `<script path>`
- Inputs: <arguments, files, formats, and valid ranges>
- Outputs: <files, stdout, exit codes, or machine-readable result>
- Side effects: <created or modified state>
- Idempotency: <what happens when it is run again>

## Execute

1. Validate inputs and dependencies before running the script.
2. Resolve explicit input and output paths.
3. Run the script with <documented invocation>.
4. Interpret exit status and structured output.
5. Verify <content, schema, checksum, render, or invariant>.

## Failure Handling

- Do not replace the deterministic operation with an improvised manual approximation.
- On invalid input, report the failed validation and required correction.
- On execution failure, preserve diagnostic output and avoid claiming partial output is complete.
- Retry only when <defined safe condition>.

## Finish

Return <output location or result> and <verification evidence>.
