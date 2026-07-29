# Execution Efficiency Perspective

## Focus

View the problem through the steps, context, tools, time, sampling, and controls consumed to reach the required result.

## Important Dimensions

- stage count and critical path;
- repeated reads and redundant tool calls;
- sampling, retry, and recovery work;
- token and context consumption;
- verification and control cost;
- contribution of each step to a decision or failure boundary; and
- relationship between execution cost, reliability, and task risk.

## Useful Indicators

- total steps and critical-path steps;
- repeated-read rate;
- tool-call count and no-result call rate;
- token or loaded-context volume;
- wall-clock execution time;
- retry and recovery frequency;
- samples per stable conclusion;
- verification cost as a share of total cost; and
- cost concentration by stage or path.

Step count alone is a weak indicator of execution efficiency when reliability, recovery, or decision evidence changes.
