# Form a Solution Hypothesis

Create one deliberately small hypothesis from the confirmed problem:

- **Core cause:** the current best explanation for why the baseline misses the objective.
- **Solution:** how the Skill should change Agent action or judgment to address that cause.
- **Lifecycle action:** `create`, `patch`, `rewrite`, `split`, or `merge`.
- **Implementation shape:** for creation, start with one Skill; use a composite successor only when execution evidence later supports independent components. For iteration, use a composite only when current evidence already supports it.
- **Skill template:** choose one primary ID from [02a-skill-template-catalog.md](02a-skill-template-catalog.md) by the mechanism the Agent must reliably execute.
- **Additional information:** include only a fact needed to build or judge this hypothesis.

Persist it through the selected runtime. Do not copy the problem, test procedure, file plan, generic risks, candidate wording, or predicted results into the hypothesis.

Build only after the hypothesis is coherent. A different core cause, solution route, lifecycle action, primary template, implementation shape, component boundary, or control-flow topology is a successor hypothesis rather than a repair to the current one.
