# Build a Single-Skill Candidate

Use this path when the active hypothesis calls for one Skill. Build or edit the candidate at the authorized target under the selected runtime's version policy.

For `create`, start from the chosen template. For `patch`, change only the evidenced defect when the existing structure remains sound. For `rewrite`, replace only the structure invalidated by the hypothesis while preserving unrelated validated behavior. Use `split` or `merge` only when the confirmed solution boundary justifies it.

## Implement the Hypothesis

- Follow the selected template's structure and remove unused optional sections and placeholders.
- Put trigger information in the frontmatter description using a clear `Use when ...` formulation.
- Include only instructions that implement the solution hypothesis or protect confirmed behavior.
- Reuse existing scripts, references, and assets when they remain valid. Add resources only when they provide repeated or deterministic value.
- Keep `SKILL.md` concise and progressively disclose specialized or variant-specific instructions through direct references.
- Validate executable scripts by running them. Validate the Skill's metadata and local references before behavioral testing.

Treat each structurally valid Git state or host-provided immutable revision as one candidate identity. Do not copy the complete candidate into a revision directory. Do not edit a candidate while an evaluation is executing against it.

A small evidence-backed implementation repair may retain the same hypothesis. If execution reveals an independently callable responsibility with its own input/output and acceptance boundary plus credible reuse or separate evolution, route through [06-diagnose-and-iterate.md](06-diagnose-and-iterate.md) and create a composite successor instead of splitting opportunistically.
