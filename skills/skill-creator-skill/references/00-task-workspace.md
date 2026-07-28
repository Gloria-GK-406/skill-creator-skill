# Initialize the Task Workspace

Create or resume this task-scoped workspace inside the working project:

```text
.skillcreator/
└── <problem-name>/
    ├── skill-problem-content.yaml
    ├── skill-problem-content.sha256
    ├── problem-history/                 # Create only if a sealed problem is reopened.
    ├── baseline/
    │   └── run-001/
    │       ├── baseline-run.yaml
    │       ├── baseline-run.sha256
    │       └── artifacts/               # Exact no-Skill output, logs, traces, and supplied samples.
    ├── evaluation/
    │   └── cases.yaml
    ├── solution-001/
    │   ├── solution.yaml
    │   ├── solution.sha256
    │   ├── skill/                       # Current single-Skill candidate.
    │   ├── composition.yaml             # Composite only; sealed component and edge graph.
    │   ├── composition.sha256           # Composite only.
    │   ├── bundle/                      # Composite only; current complete candidate bundle.
    │   ├── evaluation/                  # Composite-only component, interface, and path suites.
    │   ├── results/
    │   │   └── run-001/
    │   │       ├── test-run.yaml
    │   │       ├── candidate-snapshot/  # Exact Skill tested, unless an immutable revision is referenced.
    │   │       └── artifacts/           # Outputs, logs, traces, and rendered results.
    │   └── result.yaml                  # Terminal conclusion for this hypothesis.
    ├── solution-002/
    │   └── ...
    ├── result.yaml                      # Skill-created or no-skill-needed task conclusion.
    ├── skill/                           # Create only for an accepted single candidate.
    └── bundle/                          # Create only for an accepted composite candidate.
```

Normalize `<problem-name>` to a short lowercase hyphenated name. Do not overwrite an existing problem workspace; inspect and resume its current state.

Use the bundled templates as follows:

- Copy `assets/skill-problem-content.yaml` to `skill-problem-content.yaml`.
- Copy `assets/baseline-run.yaml` to each `baseline/run-NNN/baseline-run.yaml` when attempting or recording a baseline reproduction.
- Copy `assets/evaluation-cases.yaml` to `evaluation/cases.yaml`.
- Copy `assets/solution.yaml` to each `solution-NNN/solution.yaml`.
- Copy `assets/composition.yaml` only for a composite solution with verified decomposition evidence.
- Copy `assets/component-evaluation-cases.yaml` only for required composite component, interface, and path suites.
- Copy `assets/test-run.yaml` to each `results/run-NNN/test-run.yaml`.
- Copy `assets/solution-result.yaml` to each terminal `solution-NNN/result.yaml`.
- Copy `assets/task-result.yaml` to the root `result.yaml` only when producing the overall conclusion.
- Copy `assets/no-skill-result.yaml` to the root `result.yaml` instead when the sealed disposition is `no-skill-needed`.

Treat these YAML files as canonical state. Store large raw evidence in the referenced directories instead of embedding it in YAML. Do not create composite files for a single solution merely because its workflow contains multiple stages.

After creating the workspace and problem template, return to the router. Do not create a baseline run until the initial problem description can supply an exact request, artifact, or other reproducible input. Do not create evaluation or solution files yet.
