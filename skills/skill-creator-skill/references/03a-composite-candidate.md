# Write a Composite Candidate

Use this path only after the boundary and topology perspective selects a composite target topology. Implement that topology without reopening the split, merge, or boundary decision.

## Write the Composition

- Create or update the coordinator and component Skills named by the selected topology.
- Put entry routing, stage order, transfers, and root completion in the coordinator.
- Put each assigned independently executable responsibility in its component.
- Implement the selected inputs, outputs, handoffs, failure behavior, and dependency direction without adding new boundaries.
- For an existing composite, change only the coordinator and components required by the selected solution and preserve the rest.

Return one complete composite candidate that matches the selected topology.
