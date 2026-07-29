# Routing Decision

- TaskContract: `./TaskContract.md`
- Contract revision: `1`
- Selected workflow: `single-spec-workflow`
- Boundary evidence: The two runtime paths serve one Skill and one shared acceptance boundary; neither is independently deliverable because `SKILL.md` must route coherently between them.

## Controller Selection

- Controller: `sdd-lite`
- Profile source: `documentation`
- Rationale: The change is local, Git-recoverable, and structurally well-defined. No unresolved design choice earns a separate plan, and focused reference/route validation gives fast feedback.
