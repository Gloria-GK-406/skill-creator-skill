# Routing Decision

- TaskContract: `./TaskContract.md`
- Contract revision: `1`
- Selected workflow: `single-spec-workflow`
- Boundary evidence: The router, route modules, shared controller, perspective catalog, and structural validation form one behavior-preserving architecture outcome. None is independently acceptable or safely releasable without the others, so one Spec and one rollback boundary are sufficient.

## Controller Selection

- Controller: `sdd-standard`
- Profile source: `documentation`
- Rationale: Skeleton score `-2` (failure consequence `-2`, recovery `-2`, exposure `0`, error likelihood `+2`, rework amplification `+2`, detectability `0`, verification feedback cost `-1`, continuity `-1`). Git recovery and fast local checks limit consequence, but route/control/reference coupling can amplify an early structural mistake. Standard's automatic deliverable review earns its cost by checking that progressive disclosure remains coherent and that legacy lifecycle capabilities stay reachable; the documentation Profile fits because the deliverable is a Skill instruction architecture rather than executable product behavior.
