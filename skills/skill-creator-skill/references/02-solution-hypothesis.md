# Define and Seal One Solution Hypothesis

Proceed only when the current problem is sealed with `skill_decision.disposition: proceed-to-solution` and its checksum verifies.

Create the next `solution-NNN/` directory from `assets/solution.yaml`. Keep this record deliberately small:

1. Bind `problem_ref.revision` and `problem_ref.sha256` to the sealed problem.
2. State one `core_problem_hypothesis` about the cause that matters to intervention.
3. State one `solution_hypothesis` describing how a Skill could address that cause.
4. Select one `skill_template` ID from `02a-skill-template-catalog.md` by the mechanism that must make the candidate reliable.
5. Use `implementation_shape: single` unless evidence already shows independently callable responsibilities with distinct input/output and acceptance boundaries.
6. For a composite solution, execute `03a-composite-candidate.md`, seal `composition.yaml`, and add only its `composition_sha256`. Omit this field for a single solution.

Do not copy the problem, acceptance cases, test procedure, file plan, risks, candidate wording, or predicted results into the solution record. Do not add generic carry-over fields.

Set `status: sealed`, write `solution.sha256`, and stop editing. A different core hypothesis, solution route, primary template, implementation shape, component boundary, or control-flow topology requires a new solution directory.
