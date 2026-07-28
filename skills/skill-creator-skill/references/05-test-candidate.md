# Test the Candidate

For each execution, create `solution-NNN/results/run-NNN/` from `assets/test-run.yaml`.

Before execution:

1. Set `scope` to `root`, `component`, `interface`, or `path`, and set `evaluation.target_ref` to `root` or the matching composition ID.
2. Bind `solution_ref` to the sealed solution.
3. Snapshot the exact tested Skill or bundle and record its complete `candidate.file_manifest`; a manifest is complete only when it lists every regular file under the snapshot and no absent file. For composite work, also add `candidate.composition_sha256` and one exact component revision and complete component-local manifest per composition component.
4. Copy the complete selected case, unchanged, to `evaluation-case.yaml` and bind it in `evaluation.snapshot` by path and SHA-256. The validator must find that exact case in the current or preserved sealed suite for `scope` and `evaluation.target_ref`.

Use a fresh subagent when available, otherwise a fresh independent session and record the limitation. Present normal work using the candidate Skill. Supply only the request and artifacts a real user would provide; do not leak baseline output, hidden comparison conditions, suspected defects, previous verdicts, or solution rationale.

Keep material conditions equivalent to the bound baseline. Paths in `assessment.comparison.baseline_refs` are problem-workspace-relative and carry the verified baseline-run digest. Preserve externally observable actions and every request, input, output, log, or trace in `observation.artifacts` with digest. Every assessment and verdict `evidence_refs` item must name one of those observation artifact paths, resolve to an artifact declared by a bound baseline run, or use an explicit nonempty `external:<reference>` form. Do not use private chain-of-thought as evidence.

Assess three questions separately:

1. Did the Skill activate when appropriate and were its material instructions followed?
2. Did the result meet the predeclared observable condition?
3. Did it improve against or preserve the frozen baseline without damaging protected behavior?

For modification, compare against the frozen existing-Skill run and explicitly check the protected nearby behavior identified during problem definition. Do not count preservation of exact prose, headings, field order, or implementation shape as a benefit unless a real consumer depends on it.

A passing functional run requires activation when applicable, followed Skill behavior, met acceptance, `improved` or required `preserved` comparison, and `verdict.route: none`. A passing `negative-trigger` run records `activated: no`; use `followed: yes` when the Agent demonstrably applied the Skill's trigger boundary, or `followed: not-applicable` when non-activation means no Skill instruction was executed. It must still meet acceptance and preserve normal behavior. A failed run records the diagnostic route from `06-diagnose-and-iterate.md`; `decomposition-required` is a first-class route. Seal the completed run and write `test-run.sha256` before changing any candidate.

For subjective comparison, blind the baseline and candidate mechanisms when practical and preserve the user's judgment as an artifact or external reference.

## Composite Local Loop

For an isolated component or coordinator implementation failure with valid sealed contracts:

1. freeze the failing boundary artifacts and complete bundle identity;
2. revise only the failing component or coordinator, producing a new component revision and complete-bundle revision;
3. rerun its local suite;
4. rerun every directly affected interface;
5. rerun every impacted path;
6. run the complete root suite on that same bundle revision.

Local passes are diagnostic only. Do not accept until affected interfaces and paths plus the root suite pass on one complete bundle revision.
