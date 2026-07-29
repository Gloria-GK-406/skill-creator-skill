# State, Failure, and Recovery Perspective

## Focus

View the problem through whether one logical intent remains coherent as execution moves through time, state transitions, interruption, partial completion, and re-entry.

## Important Dimensions

- identity of the unit of work across execution boundaries;
- relationship between recorded progress and actual effects;
- continuity of invariants as state changes;
- distinction between continuation, repetition, replacement, and completion;
- boundaries of partial completion and reversibility; and
- ability to identify an authoritative current and terminal state.

## Useful Indicators

- recorded state and externally observable state disagree;
- the outcome depends on where execution was interrupted;
- re-entering the same intent changes or duplicates its effects unexpectedly;
- a reachable state has no coherent next or terminal interpretation;
- partial work is invisible or misleading to the next actor;
- more than one state appears authoritative; and
- completion cannot be distinguished from abandonment or incomplete progress.

Success on an uninterrupted path is a weak indicator of state correctness.
