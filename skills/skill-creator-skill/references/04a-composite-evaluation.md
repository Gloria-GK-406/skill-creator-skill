# Define Composite Evaluation Suites

Create solution-local diagnostic suites only after `composition.yaml` is sealed. Copy `assets/component-evaluation-cases.yaml` as needed:

```text
solution-NNN/evaluation/
├── components/<component-id>/cases.yaml
├── interfaces/<edge-id>/cases.yaml
└── paths/<path-id>/cases.yaml
```

## Component Suites

Give each generated component a suite derived from its sealed responsibility and acceptance contract. Use exact boundary inputs captured from a root or path run when available. A synthetic fixture must satisfy the same recorded input contract and state its limitation.

Freeze a local baseline from one of: the corresponding behavior in the prior single candidate, a captured failing system run, the prior component revision, an existing reused Skill, or a no-Skill execution of the component task. Record which source was used. Do not compare a component directly with the root no-Skill output when they perform different tasks.

## Interface Suites

Give each edge a suite that verifies upstream output satisfies the downstream input contract, required information is preserved, and an invalid transfer produces the declared recovery or stop behavior. Interface success does not prove either component's full behavior.

## Path Suites

Create path suites for representative routes through more than one component, especially routes containing a failed or changed node. A path suite verifies routing, state advancement, handoff, and the resulting partial outcome without replacing the root evaluation.

Define every condition before execution. Agent-created suites are implementation diagnostics; only the root suite derived from the sealed problem decides whether the user objective is met.
