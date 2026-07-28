# Define and Seal One Solution Hypothesis

Proceed only when the sealed problem has `skill_need.disposition: proceed-to-solution`. A `no-skill-needed` or unresolved disposition must never create a solution directory.

Create the next zero-padded directory, beginning with `solution-001`, and copy `assets/solution.yaml` into it. Describe only one possible route from the sealed problem to a candidate Skill.

1. Set `problem_sha256` to the verified digest of the sealed problem.
2. Write `core_problem_hypothesis`: the hypothesized core cause of the observed problem.
3. Write `solution_hypothesis`: the hypothesized way a Skill could address that cause.
4. Read `02a-skill-template-catalog.md`, select one primary template by the mechanism that makes the proposed Skill reliable, and set `skill_template` to its stable template ID.
5. Put only genuinely necessary carry-over information in `additional_info`; otherwise keep `[]`.

Do not copy the problem definition, acceptance criteria, test design, candidate wording, file layout, implementation plan, risks, or predicted results into this file. Those belong to the sealed problem, candidate Skill, or test evidence.

Do not put a template path, copied template text, secondary template, or applicability explanation in `skill_template`. Put only the selected stable ID; the catalog preserves its meaning and resolves it to the bundled asset.

Set `status` to `sealed`, stop editing the file, and write a standard SHA-256 checksum line to `solution.sha256` before generating the candidate Skill. A different core hypothesis, solution hypothesis, or primary Skill template requires a new `solution-NNN` directory.
