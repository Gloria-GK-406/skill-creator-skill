# Build a Composite Candidate

Use this stage only when `solution.yaml` has `implementation_shape: composite`. During solution definition, execute **Seal the Composition** before sealing `solution.yaml`; after both files are sealed, execute **Build the Bundle**. A composite solution is a coordinator plus independently callable component Skills; it is not a folder split made only to shorten files.

## Seal the Composition

Create `composition.yaml` from `assets/composition.yaml` before sealing the solution:

- define exactly one coordinator;
- give every component one responsibility, explicit input/output contracts, independent acceptance, and an evaluation path;
- include generated, reused, and shared-rules Skills only when each is independently callable from its declared contract;
- pin every reused Skill to an exact source reference and digest; generated content is pinned later by candidate manifests;
- define every inter-component transfer as a typed edge;
- keep root user acceptance out of component contracts;
- reject dependency cycles unless the workflow explicitly models a bounded loop with a stopping condition.

Set the manifest to `sealed`, write `composition.sha256`, and stop editing it. Adding or removing a component, changing a responsibility boundary, changing an edge contract, or changing the main control-flow topology requires closing this solution and creating a successor with a new composition revision.

## Build the Bundle

Create the candidate under:

```text
solution-NNN/
├── composition.yaml
├── composition.sha256
├── bundle/
│   └── skills/
│       ├── <coordinator-id>/
│       └── <component-id>/
├── component-revisions/
│   └── <component-id>/revision-NNN/
└── candidate-revisions/
    └── revision-NNN/                    # Immutable snapshot of the complete bundle.
```

Use the solution's primary template for the coordinator. Resolve each component's template from the sealed composition manifest. Keep routing, stage order, input/output selection, and completion gates in the coordinator; keep the independently executable method inside the component Skill. Do not duplicate the same operating instructions in both.

Every component change creates an immutable component revision and a new immutable complete-bundle candidate revision. Record a manifest for the entire bundle and for each component. A local component test may execute one component with frozen boundary artifacts, but it must still identify the complete bundle revision from which that component came.

Validate every Skill structurally, validate all declared paths and component IDs against `composition.yaml`, and return to the router. Component and interface suites are created only through `04a-composite-evaluation.md`.
