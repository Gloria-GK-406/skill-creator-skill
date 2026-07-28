# Build or Repair the Candidate Skill

Create one complete Skill under `solution-NNN/skill/` from the sealed core problem hypothesis, solution hypothesis, lifecycle action, and selected Skill template when `implementation_shape` is `single`. For `composite`, read and execute [03a-composite-candidate.md](03a-composite-candidate.md) instead.

For `create`, start from the selected template. For `patch` or `rewrite`, first copy the complete frozen existing Skill into the candidate directory. Patch only the evidenced bounded defect when its structure remains sound. Rewrite only the parts justified by the sealed hypothesis, while preserving unrelated resources and validated behavior. Never edit the source Skill during candidate construction. For `split` or `merge`, use the composite path when independently callable responsibilities remain separate; do not force a bundle when the accepted result is genuinely one Skill.

Resolve the sealed `skill_template` ID through `02a-skill-template-catalog.md`. For `create`, use the matching file in `assets/skill-templates/` as the starting `SKILL.md`; for modification, use it as a structural reference rather than overwriting validated existing content. The asset is a minimal structure, not a questionnaire:

- Replace every placeholder with content justified by the sealed problem and solution.
- Remove unused optional sections instead of filling them with generic prose.
- Add or borrow a small section only when the sealed problem requires it; do not merge another full template into the candidate.
- If a different template becomes primary, close this solution rather than changing its sealed template choice.

- Define its trigger, responsibility boundary, result, and stopping condition.
- Write `description` as a trigger-only sentence beginning with `Use when `. Name the observable request or situation that should load the Skill; do not prepend a summary of what the Skill is or does.
- Encode only the selected intervention, confirmed constraints, and required operating knowledge.
- Put always-required instructions in `SKILL.md`.
- Put conditional knowledge in directly linked `references/`.
- Put deterministic repeated operations in tested `scripts/`.
- Put reusable output materials in `assets/`.
- Remove conversation history, apologies, temporary rationales, and obsolete patches.
- Validate structure and metadata before behavioral testing.

Treat each structurally valid state as one testable candidate revision. Before testing, remove stale files, validate the complete Skill, and be able to snapshot every file with a manifest. Do not edit a revision while its test is running.

Small implementation changes may create the next candidate revision within the same solution, but must not change the sealed core problem hypothesis, solution hypothesis, or Skill template. Apply one evidence-backed change at a time so the next comparison can attribute the effect.

If candidate execution or test evidence shows that one stage has an independently callable input/output contract, independent acceptance, and credible reuse or separate evolution value, do not split it inside the current single-Skill solution. Route the evidence through `06-diagnose-and-iterate.md`, close the solution as `superseded` with `decomposition-required`, and create a composite successor. Stage count or file length alone is not decomposition evidence.

Return to the router after the candidate passes structural validation. The test stage owns subagent execution and baseline comparison; do not judge the hypothesis from authoring intuition.
