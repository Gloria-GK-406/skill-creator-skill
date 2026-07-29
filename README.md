# Skill Creator Skill

A Codex plugin repository for creating, modifying, and validating reusable skills.

## Structure

```text
.
├── .codex-plugin/plugin.json
├── docs/
│   ├── design-directions.md
│   ├── discussion-findings.md
│   ├── observable-paths-as-skill-core.md
│   ├── reference-skills/      # Versioned upstream samples for analysis
│   └── skill-templates/       # Experimental, self-contained SKILL.md skeletons
├── package.json
└── skills/
    └── skill-creator-skill/
        ├── SKILL.md
        ├── agents/openai.yaml
        ├── assets/skill-templates/
        └── references/
            ├── runtime-sdd.md
            ├── runtime-standalone.md
            └── lifecycle-stage instructions
```

The repository follows the same plugin-style layout as `rks-knowledge-db-skill`: repository-level metadata stays at the root, while each publishable skill lives under `skills/`.

The experimental template catalog is documented in [`docs/skill-templates/catalog.md`](docs/skill-templates/catalog.md). Each template is self-contained; there is no shared runtime skeleton or inheritance mechanism.

Versioned third-party samples and local analysis live under [`docs/reference-skills/`](docs/reference-skills/). They are research inputs, not registered or installed skills.

The Skill uses the active SDD controller's native runtime when hosted and one lightweight runtime document when standalone.

Validate metadata and local references with:

```text
ruby tests/skill-creator-skill/validate_workflow_contract.rb
```

Run the installed Skill validator separately when packaging or publishing.
