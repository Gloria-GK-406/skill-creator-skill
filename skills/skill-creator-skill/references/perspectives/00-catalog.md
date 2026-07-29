# Analysis Perspective Catalog

This catalog is an internal dispatch surface for the parent Skill. Correctness work selects a perspective from observed evidence; creation optimization uses a separate fixed order.

Perspective files provide only analytical focus, important dimensions, and useful indicators. They describe the governing problem and its key tensions rather than enumerating familiar remedies or mechanisms; let the Agent derive the relevant knowledge once the perspective is selected. They prescribe no diagnostic procedure, verdict, mutation, or next action. Treat indicators as relevant signals rather than a mandatory checklist or universal threshold.

## Correctness Routing

Diagnose candidate behavior before selecting a perspective. Load only the perspective that tests the evidenced cause.

| Observed signal | Perspective | Causal question |
|---|---|---|
| Activation wording, instruction clarity, context placement, or progressive disclosure causes the failure | [Instruction and context design](02-instruction-context.md) | Does instruction or context design explain the observed behavior? |
| Runtime state or artifacts cause loss, conflict, or invalid recovery | [Runtime and artifacts](03-runtime-artifacts.md) | Does runtime representation prevent correct execution? |
| Avoidable work or disproportionate controls cause an acceptance or cost failure | [Execution efficiency](04-execution-efficiency.md) | Does execution cost itself prevent the required result? |
| The comparison, oracle, coverage, or evidence is unreliable | [Evaluation and reliability](05-evaluation-reliability.md) | Is the apparent failure caused by the evaluation rather than the Skill? |
| Authority, target scope, consequence, or data exposure does not match the user's intent | [Safety, authority, and data](06-safety-authority-data.md) | Does the Skill preserve the intended boundary between permission, capability, consequence, and information? |
| The available tool, interface, dependency, or execution surface does not fit the requested capability | [Tool, interface, and environment fit](07-tool-interface-environment.md) | Does the external execution surface faithfully support the Skill's intended operation? |
| Behavior becomes inconsistent across transitions, interruption, partial completion, or re-entry | [State, failure, and recovery](08-state-failure-recovery.md) | Does one logical intent remain coherent as execution state changes? |
| The Agent and user do not share the right uncertainty, judgment, or decision boundary | [User interaction and decision ownership](09-user-interaction-decision.md) | Is each consequential judgment made by the party with the necessary information and authority? |
| The delivered result is formally present but unusable, incomplete, damaged, or misleading to its consumer | [Output and artifact fidelity](10-output-artifact-fidelity.md) | Does the delivered representation preserve the meaning and utility required by its consumer? |
| A conclusion depends on weak, stale, conflicting, or unsupported knowledge | [Knowledge, sources, and freshness](11-knowledge-sources-freshness.md) | Is the strength of each material conclusion warranted by the available knowledge? |
| A failure or action cannot be reconstructed, attributed, or audited from available execution evidence | [Observability and diagnosability](12-observability-diagnosability.md) | Does the execution expose enough causal evidence to explain what happened without distorting or overexposing it? |

Creation correctness loads one perspective selected from observed evidence. Targeted iteration loads only the selected perspective for each pass and may switch on a later pass when new evidence changes the causal question. Neither mode performs a full audit.

## Creation Optimization Order

After the complete candidate passes its root evaluation, run these efficiency perspectives once in order:

| Order | Perspective | Optimization boundary |
|---|---|---|
| 1 | [Boundary and topology](01-boundary-topology.md) | Simplify topology or justify split or merge from invocation, loading, reuse, ownership, or separate-evolution value. |
| 2 | [Runtime and artifacts](03-runtime-artifacts.md) | Remove duplicated or low-value state and artifacts while preserving recovery and authority. |
| 3 | [Execution efficiency](04-execution-efficiency.md) | Reduce avoidable steps, reads, tool calls, checks, and context cost without weakening accepted behavior. |

Instruction strength and evaluation design are not fixed optimization passes. Reopen them only when observed correctness or evidence failure requires it. Token reduction belongs to execution efficiency only when it preserves behavior.

Use the outcome and mutation rules from [Staged Iteration Control](../control/staged-iteration.md).

## Perspective Boundary

Each perspective owns one causal question. It may expose adjacent signals, but the Agent interprets the evidence and chooses any response under the active route and controller. Cross-perspective conflicts are resolved against the root objective rather than by expanding one lens into a general audit.

Use the perspective only as an analysis lens; keep outcome formatting and mutation authority in the shared controller.
