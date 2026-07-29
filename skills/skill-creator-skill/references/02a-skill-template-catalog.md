# Skill Template Catalog

Choose one template by the main mechanism that makes the Skill reliable. Record its stable ID in the active solution hypothesis; do not persist a template filesystem path as lifecycle state.

Templates are starting structures, not forms that must be filled completely. When building the candidate, remove unused optional sections and all placeholder text. Add sections only when the confirmed problem or chosen solution requires them.

The `description` placeholder inside each asset is only an invocation condition. Write it as `Use when <observable request or situation>`. Do not introduce it with a capability summary such as “Creates…”, “Reviews…”, or “This Skill…”. It is part of the generated Skill's required metadata, not an explanation of when to choose that template; template selection belongs only in this catalog.

## Catalog

| Template ID | Choose when correctness mainly depends on | Do not choose merely because |
| --- | --- | --- |
| `knowledge-guidance` | applying stable domain rules, policies, heuristics, or decision guidance | the Skill contains background knowledge alongside a stronger mechanism below |
| `research-retrieval` | finding current or external evidence, judging sources, and synthesizing supported conclusions | the Skill reads bundled references only |
| `interactive-clarification` | eliciting missing human judgments and maintaining a shared working model across dialogue | the workflow asks one incidental clarification question |
| `workflow-methodology` | executing a mostly linear, stage-gated method with explicit branches and recovery | the Skill has more than one instruction |
| `tool-api-operator` | safely reading or changing external state through tools or APIs | a bundled script is only used for local deterministic computation |
| `deterministic-automation` | running repeatable computation or file processing whose contract can be checked | the Skill merely mentions commands or tools |
| `artifact-builder-editor` | creating or editing a durable artifact and verifying its structural or visual quality | an external API happens to store the final artifact |
| `review-evaluation` | comparing evidence against an authority or rubric and issuing findings or a verdict | the Skill gives general improvement advice without a defined review baseline |
| `router-state-machine` | observing durable state and selecting one valid transition among multiple stages | a linear workflow has a few conditional branches |
| `meta-lifecycle` | creating, updating, validating, packaging, or retiring reusable agent capabilities | the Skill manages ordinary task files rather than a capability lifecycle |

## Resolve Ambiguous Choices

- `knowledge-guidance` vs `interactive-clarification`: choose guidance when known rules drive the answer; choose clarification when unknown user judgments must be discovered before a correct answer exists.
- `workflow-methodology` vs `router-state-machine`: choose workflow when the current invocation owns a sequence; choose router when persistent observable state determines which stage may run now.
- `tool-api-operator` vs `deterministic-automation`: choose operator when authority, target resolution, remote state, retries, or side effects dominate; choose automation when the same validated input should produce a reproducible local result.
- `tool-api-operator` vs `artifact-builder-editor`: choose artifact when output fidelity and artifact QA dominate; choose operator when safe external-state mutation dominates.
- `knowledge-guidance` vs `review-evaluation`: choose review when claims must be tied to evidence and a baseline, usually with findings or a verdict.
- `meta-lifecycle` vs `router-state-machine`: choose lifecycle when the managed object is itself a reusable capability; use the router template as the primary choice only when state routing is the central intervention.

## Composition Rule

Select exactly one primary template. Borrow a small section from another template only when the sealed problem requires it. If two templates both appear to be primary, narrow the Skill boundary or record a new solution hypothesis instead of merging two full templates.

## Template Assets

| Template ID | Asset |
| --- | --- |
| `knowledge-guidance` | [knowledge-guidance.md](../assets/skill-templates/knowledge-guidance.md) |
| `research-retrieval` | [research-retrieval.md](../assets/skill-templates/research-retrieval.md) |
| `interactive-clarification` | [interactive-clarification.md](../assets/skill-templates/interactive-clarification.md) |
| `workflow-methodology` | [workflow-methodology.md](../assets/skill-templates/workflow-methodology.md) |
| `tool-api-operator` | [tool-api-operator.md](../assets/skill-templates/tool-api-operator.md) |
| `deterministic-automation` | [deterministic-automation.md](../assets/skill-templates/deterministic-automation.md) |
| `artifact-builder-editor` | [artifact-builder-editor.md](../assets/skill-templates/artifact-builder-editor.md) |
| `review-evaluation` | [review-evaluation.md](../assets/skill-templates/review-evaluation.md) |
| `router-state-machine` | [router-state-machine.md](../assets/skill-templates/router-state-machine.md) |
| `meta-lifecycle` | [meta-lifecycle.md](../assets/skill-templates/meta-lifecycle.md) |
