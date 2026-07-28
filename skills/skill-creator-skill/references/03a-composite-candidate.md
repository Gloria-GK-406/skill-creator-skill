# Build a Composite Candidate

Use this stage only for `implementation_shape: composite`. A composite candidate is one coordinator plus independently callable component Skills, not a folder split made only to shorten files.

## Seal the Composition

Create `composition.yaml` from the bundled asset before sealing `solution.yaml`:

- define exactly one component with `role: coordinator`;
- give every component one responsibility plus nonempty input, output, and acceptance contracts;
- use `source: generated` without source fields, or `source: reused` with an exact `source_ref` and `source_sha256`;
- define every transfer as an edge with a contract and explicit invalid-transfer stop or recovery behavior;
- define representative multi-component paths as ordered component sequences;
- keep root user acceptance in the root evaluation, not in component contracts;
- reject cycles. A bounded iterative process belongs inside an independently terminating component, not in the composition graph.

Component Skill paths and scoped evaluation paths are derived from component, edge, and path IDs. Do not persist duplicate path fields, coordinator IDs, dependency lists, or “independently callable” booleans.

A reused `source_ref` is either an absolute filesystem path or a problem-workspace-relative path. For a file, `source_sha256` is that file's digest. For a directory, it is the SHA-256 of the canonical manifest formed by sorting every regular file by relative path and concatenating `<file-sha256><two spaces><relative-path><newline>`. Symbolic links are invalid. The validator resolves the source and verifies this digest; a plausible-looking hash alone is not a pin.

Set `status: sealed`, write `composition.sha256`, and stop editing. Add that digest to the composite `solution.yaml`. Any change to component membership, responsibilities, edge contracts, or main topology requires a successor solution.

## Build the Bundle

Build under the fixed layout:

```text
solution-NNN/
├── composition.yaml
├── composition.sha256
├── bundle/skills/<component-id>/
├── component-revisions/<component-id>/revision-NNN/
└── candidate-revisions/revision-NNN/
```

Use the solution's primary template for the coordinator and each component's declared template for that component. Keep routing, stage order, and completion gates in the coordinator; keep independently executable methods in components. Do not duplicate operating instructions.

Every component edit creates a new immutable component revision and complete-bundle revision. Manifest every file in both scopes. In each run, `candidate.component_revisions` contains exactly one entry per composition component: `id`, positive `revision`, fixed `snapshot_path: skills/<component-id>/`, and a complete component-local `file_manifest`. Every component manifest must be an exact subset of the complete bundle manifest. Validate each Skill and the composition before routing to evaluation.
