# Finalize the Skill Creation Task

After one solution is accepted:

1. Verify its `result.yaml` and checksum, its cited passing runs, and one consistent accepted candidate revision and manifest.
2. Copy that exact single candidate to root `skill/`, or the exact composite bundle to root `bundle/`.
3. Verify every promoted file against the accepted complete manifest and reject any undeclared extra file.
4. Create root `result.yaml` from `assets/task-result.yaml`.
5. Record each attempted solution's terminal result by path and digest, identify the one accepted solution and its solution digest, and bind the promoted artifact to one accepted passing root run plus its exact manifest. Add `composition_sha256` only for composite output.
6. Record only material known limits and remaining uncertainty, seal with `result.sha256`, then run the workspace validator.

The validator must establish that the selected attempt is accepted, the source run belongs to it, the result and run agree on one candidate manifest, and the promoted files match that manifest. Do not edit the promoted artifact independently; further changes require another tested revision or solution.
