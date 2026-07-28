# Finalize the Skill Creation Task

When one solution passes the agreed evaluation:

1. Confirm it has an accepted `result.yaml` whose run evidence includes successful root baseline comparisons and regression coverage. A composite result must additionally reference successful required component, interface, and impacted-path runs for the same complete-bundle revision.
2. For `single`, copy its exact accepted candidate into the root `skill/` directory. For `composite`, copy the exact accepted complete bundle into the root `bundle/` directory, including its sealed composition manifest and every bound component revision.
3. Verify the promoted files match the accepted candidate snapshot or complete-bundle file manifest.
4. Copy `assets/task-result.yaml` to the root `result.yaml`, keep `outcome: skill-created`, and record the artifact shape, problem revision, all attempted solutions, selected solution, acceptance evidence, final file manifest, component manifests when applicable, known limits, and remaining uncertainty.
5. Mark the task complete only after every promoted Skill passes structural validation and the promoted artifact passes the agreed behavioral, interface, path, and root regression tests applicable to its shape.

Treat the root `skill/` or `bundle/` as the final promoted artifact. Do not edit it independently of the accepted solution; start another tested candidate revision or solution if further changes are needed.

Confirm that the sealed problem contains no solution design, every test result identifies the exact candidate and component set it evaluated, every closed solution has a terminal result, the root result selects one accepted solution, and the promoted Skill or bundle exactly matches the accepted candidate.
