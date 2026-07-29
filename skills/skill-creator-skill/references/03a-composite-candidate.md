# Build a Composite Candidate

Use this path only when the active hypothesis requires a coordinator plus independently callable component Skills. Do not split merely to shorten files or stage instructions.

## Define the Composition

- Give each component one independently callable responsibility, explicit input and output, and local acceptance boundary.
- Keep routing, stage order, transfer decisions, and root completion in the coordinator.
- Keep independently executable methods inside their components.
- Define what each handoff must preserve and how invalid transfers stop or recover.
- Keep the graph acyclic. A bounded internal iteration belongs inside a component that can terminate independently.
- Reuse an existing Skill only at a known version identity and preserve its own responsibility boundary.

Represent the composition in the candidate Skill bundle and the selected runtime's current hypothesis or host-native design artifact. Do not introduce a second composition schema merely to duplicate paths and dependencies that the bundle or host already establishes.

## Iterate Locally, Verify Globally

When one component fails while its boundary remains valid, revise only that component under the active version policy. Rerun its local cases, affected interfaces, impacted multi-component paths, then the entire root evaluation on one consistent complete-bundle revision.

Changing component membership, responsibilities, handoff contracts, or main topology creates a successor hypothesis. Component-local success never establishes root acceptance by itself.
