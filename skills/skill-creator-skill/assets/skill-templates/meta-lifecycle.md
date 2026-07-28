---
name: <skill-name>
description: Use when <a reusable capability must be created, updated, validated, packaged, published, or retired>
---

# <Skill Title>

<State the capability lifecycle outcome this Skill owns.>

## Capability Boundary

- Managed object: <Skill, plugin, template, or other reusable capability>
- Supported actions: <create, update, validate, package, publish, or retire>
- Source of truth: <location and precedence>
- Required compatibility: <runtime, schema, or consumer>

## Establish the Need

1. Identify the user outcome and observed capability gap.
2. Separate confirmed evidence from proposed implementation.
3. Define how improvement or completion will be observed.
4. Stop when the requested capability would be unsafe, indistinguishable, or outside the supported boundary.

## Choose the Lifecycle Action

| Condition | Action |
| --- | --- |
| <no suitable capability exists> | <create path> |
| <a suitable capability exists but is incomplete> | <update path> |
| <structure or behavior is uncertain> | <validate path> |
| <capability is accepted and ready> | <package or publish path> |

## Execute

1. Inspect the current capability and related resources.
2. Apply the smallest lifecycle action that addresses the confirmed need.
3. Keep reusable instructions separate from conditional references, deterministic scripts, and output assets.
4. Preserve provenance, version, and compatibility evidence required for handoff or rollback.

## Validate and Handoff

- Validate structure and metadata.
- Test activation separately from output behavior.
- Compare observable results with the confirmed need.
- Deliver the accepted capability, evidence, known limitations, and next lifecycle action.
