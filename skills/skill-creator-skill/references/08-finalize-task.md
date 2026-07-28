# Finalize the Skill Creation Task

When one solution passes the agreed evaluation:

1. Confirm it has an accepted `result.yaml` whose run evidence includes successful baseline comparisons and regression coverage.
2. Copy its exact accepted candidate into the root `skill/` directory.
3. Verify the promoted files match the accepted candidate snapshot or file manifest.
4. Copy `assets/task-result.yaml` to the root `result.yaml`, keep `outcome: skill-created`, and record the problem revision, all attempted solutions, selected solution, acceptance evidence, final file manifest, known limits, and remaining uncertainty.
5. Mark the task complete only after the promoted Skill passes structural validation and the agreed behavioral and regression tests.

Treat the root `skill/` as the final promoted artifact. Do not edit it independently of the accepted solution; start another tested candidate revision or solution if further changes are needed.

Confirm that the sealed problem contains no solution design, every test result identifies the exact candidate it evaluated, every closed solution has a terminal result, the root result selects one accepted solution, and the promoted Skill exactly matches the accepted candidate.
