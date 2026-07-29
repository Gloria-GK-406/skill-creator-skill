# Define Composite Diagnostics

Create only the local diagnostics required by the current composition and persist them through the selected runtime or host-native test artifacts.

- **Component cases** test one responsibility with contract-valid boundary inputs and a relevant local baseline.
- **Interface cases** test handoff requirements, information preservation, and invalid-transfer behavior.
- **Path cases** test routing, state advancement, and partial outcomes through representative multi-component sequences.

Define conditions before execution. Tie every result to one consistent candidate or component version identity under the active version policy. When a component changes, rerun its cases, affected interfaces, impacted paths, and finally the root evaluation.

These checks diagnose implementation and architecture. Only the complete candidate's root evaluation establishes acceptance.
