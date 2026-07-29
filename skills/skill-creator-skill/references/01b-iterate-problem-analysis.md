# Analyze an Existing Skill Problem

Use this analysis only when an accepted Skill or Skill group already exists. Complete the selected runtime's problem and baseline record before selecting or testing an improvement direction.

## 1. Define the User Need

Establish:

- the observable behavior the user wants from the existing Skill;
- the exact Skill target and accepted version identity;
- applicable and excluded contexts;
- exact requests, inputs, actual behavior, desired behavior, and protected nearby behavior; and
- user observations separately from proposed causes, diagnoses, or edits.

Inspect the exact Skill and its directly referenced resources. For subjective language, obtain concrete examples and contrasts. Confirm the need with the user when its meaning or boundary remains materially ambiguous. Do not treat the reported problem or proposed edit as proof that the baseline Skill is defective.

## 2. Demonstrate the Problem and Bind the Skill Baseline

Use either a user-provided auditable record or controlled independent runs.

An auditable record must contain the original request, inputs, material context, actual output or trace, the exact Skill version used, and the observable mismatch. A conclusion or paraphrase without the underlying record is insufficient.

For controlled runs:

1. Bind the accepted Skill version before execution and define the observable pass and failure conditions.
2. Preselect between two and five trials. Use a fresh independent subagent for each trial, with a maximum of five. If two independent runs are unavailable, use an auditable record or conclude `uncertain`; do not reuse one contaminated context as independent evidence.
3. Load the same baseline Skill version for every run. Give each subagent the normal request and task-local artifacts without the user's suspected cause, expected correction, proposed edit, or another run's output.
4. Keep model, tools, and material conditions equivalent enough to compare. Do not edit the Skill while baseline runs are active.
5. Preserve the decisive outputs or traces and complete the declared trial count. Do not add trials after seeing the results.

Classify existence separately from value:

- `demonstrated`: an auditable record or at least one valid run meets the predeclared failure condition; record the observed frequency as `failures / valid trials` when trials were run;
- `not-demonstrated`: every valid trial meets the requested behavior and no auditable failure record establishes otherwise;
- `uncertain`: the record is incomplete, the runs are blocked or materially incomparable, or the evidence cannot support either classification.

Bind the baseline to the Skill version, exact request, conditions, evidence, outcomes, and coverage limits.

## 3. Determine Modification Value

Judge whether changing the Skill is a worthwhile intervention, separately from whether a failure occurred:

- the issue or desired improvement has credible value beyond one accidental run;
- a durable Skill change can plausibly improve the behavior;
- the evidence does not instead point to a tool, environment, invalid evaluation, wrong Skill version, or isolated execution error;
- expected improvement justifies regression, context, execution, and maintenance cost; and
- the change can preserve unrelated validated behavior.

Do not accept the user's proposed cause or edit without evidence that it is relevant. Selecting a direction authorizes investigation, not mutation.

## 4. Select the Conclusion

Return exactly one value conclusion while preserving the separate existence classification:

- `valuable`: evidence establishes a material need and changing the Skill has credible reusable incremental value;
- `not-valuable`: the baseline is sufficient, the problem is not demonstrated, or changing the Skill is not worthwhile despite a real problem;
- `uncertain`: the available evidence cannot establish either conclusion within the five-trial limit.

Show the user a compact synthesis of the need, Skill baseline, existence result, modification-value reasoning, protected behavior, evidence limits, and conclusion. Only `valuable` may proceed to select and test an improvement direction. Close `not-valuable` without mutation. For `uncertain`, stop and state the specific evidence needed to continue.
