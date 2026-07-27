# Build or Repair the Candidate Skill

Create one complete Skill under `solution-NNN/skill/` from the sealed solution hypothesis.

- Define its trigger, responsibility boundary, result, and stopping condition.
- Encode only the selected intervention, confirmed constraints, and required operating knowledge.
- Put always-required instructions in `SKILL.md`.
- Put conditional knowledge in directly linked `references/`.
- Put deterministic repeated operations in tested `scripts/`.
- Put reusable output materials in `assets/`.
- Remove conversation history, apologies, temporary rationales, and obsolete patches.
- Validate structure and metadata before behavioral testing.

Track a candidate revision. Small implementation changes may update the candidate within the same solution, but must not change the sealed causal hypothesis.

Within one solution, prefer one causal implementation change at a time and remove superseded instructions. Return to the router after the candidate passes structural validation.
