# Analysis Perspective Catalog

This catalog is an internal dispatch surface for the parent Skill. Its order and lens contents are a structural baseline for later focused optimization, not a claim that the perspective set is final.

## Creation Order

| Order | Perspective | Dominant question |
|---|---|---|
| 1 | [Boundary and topology](01-boundary-topology.md) | Is this the right Skill or Skill-group boundary, including justified split or merge? |
| 2 | [Instruction and context design](02-instruction-context.md) | Are triggers, instructions, and progressive disclosure sufficiently clear and dense? |
| 3 | [Runtime and artifacts](03-runtime-artifacts.md) | Is runtime state necessary, normalized, and worth its maintenance cost? |
| 4 | [Execution efficiency](04-execution-efficiency.md) | Does the Skill reach the right result without avoidable work or disproportionate controls? |
| 5 | [Evaluation and reliability](05-evaluation-reliability.md) | Can representative evidence distinguish improvement, regressions, and uncertainty? |

Creation loads these perspectives in the listed order. Targeted iteration loads only the selected perspective. In both modes, use the outcome and mutation rules from [Staged Iteration Control](../control/staged-iteration.md).

## Perspective Boundary

Each perspective owns one causal question. It may identify likely adjacent causes but must not optimize them in the same pass. Cross-perspective conflicts are resolved against the root objective during integrated acceptance, not by expanding one lens until it becomes a general audit.

The perspective files intentionally contain only a minimal starting boundary in this structural revision. Improve their diagnostic methods one at a time in later iterations, with the same baseline and root-acceptance discipline used for any other Skill change.
