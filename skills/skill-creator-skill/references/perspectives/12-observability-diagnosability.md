# Observability and Diagnosability Perspective

## Focus

View the problem through whether an execution can be reconstructed well enough to attribute decisions, transitions, effects, and failures without obscuring the signal or overexposing information.

## Important Dimensions

- visibility of consequential decisions, transitions, and external effects;
- continuity of identity across stages, components, and execution attempts;
- causal distance between an observed symptom and its possible sources;
- diagnostic granularity relative to volume and noise;
- completeness of evidence relative to sensitive-data exposure; and
- preservation of causal context across interruption and handoff.

## Useful Indicators

- one observed failure remains equally compatible with several unrelated causes;
- an external effect cannot be associated with the decision or authority that produced it;
- available records show a result without the path that explains it;
- related evidence cannot be joined across stages or components;
- diagnostic volume obscures the small set of decision-relevant events;
- captured information exceeds what diagnosis or audit requires; and
- the last authoritative state cannot be reconstructed after interruption.

Record volume alone is a weak indicator of observability.
