# Define Composite Evaluation Suites

After sealing `composition.yaml`, create only the scoped diagnostic suites the current composition needs:

```text
solution-NNN/evaluation/
├── components/<component-id>/cases.yaml
├── interfaces/<edge-id>/cases.yaml
└── paths/<path-id>/cases.yaml
```

Each suite uses one `scope` and one matching `target_ref`, binds the sealed solution and composition digests, and follows the same case contract as the root suite. The directory name is the target identity; do not add separate component, edge, or path reference fields.

- Component suites test one responsibility with contract-valid boundary inputs and a local baseline such as a prior component revision, captured failing run, reused Skill, or no-Skill execution of that component task.
- Interface suites verify transfer contracts, information preservation, and declared behavior for invalid transfers.
- Path suites verify routing, handoff, state advancement, and the partial outcome across a representative multi-component sequence.

Bind supplied artifacts and baselines by digest. Define all conditions before execution. Seal a ready suite with `cases.sha256`; preserve replaced revisions under a `revisions/` child rather than editing them in place. Every scoped run receives a complete `evaluation-case.yaml` snapshot.

Scoped suites diagnose implementation and architecture. Only the root suite decides whether the user's objective is met.
