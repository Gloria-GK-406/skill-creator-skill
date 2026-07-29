# Boundary and Topology Perspective

Test whether responsibility boundaries, invocation boundaries, and ownership topology explain the observed problem. Inspect whether the capability is independently callable, has clear inputs and outputs, has its own acceptance boundary, and has credible reuse or separate-evolution value.

Split or merge only when this causal test returns `needed`. Stage count, file length, or aesthetic symmetry are not sufficient evidence. A split keeps root routing and acceptance in a coordinator; a merge must not erase genuinely independent responsibilities.

Use the shared [perspective outcome contract](../control/staged-iteration.md#perspective-outcome-contract). Detailed diagnostic optimization for this lens is deferred.
