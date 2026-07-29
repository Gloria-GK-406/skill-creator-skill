# Define Composite Diagnostics

Use this path only after a composite target topology has been selected. Derive the smallest local diagnostic set needed to locate faults inside that composition.

Select only applicable diagnostics:

- **Component cases** exercise one selected responsibility with contract-valid inputs and an observable local result.
- **Interface cases** exercise selected handoff inputs, outputs, information preservation, and invalid-transfer behavior.
- **Path cases** exercise coordinator routing and completion through representative multi-component sequences when behavior crosses component boundaries.

Define these conditions before executing the composite candidate. They diagnose component, interface, and routing faults; only the complete candidate's root evaluation establishes acceptance.
