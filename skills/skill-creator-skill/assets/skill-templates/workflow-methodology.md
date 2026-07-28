---
name: <skill-name>
description: Use when <the observable task requires this staged workflow and its entry conditions are met>
---

# <Skill Title>

<State the end-to-end outcome this workflow owns.>

## Preconditions

- Required input: <input>
- Required authority or state: <precondition>
- Ask or stop when: <missing precondition>

## Workflow

### 1. <Stage>

<Actions for this stage.>

Continue when: <observable exit condition>.

### 2. <Stage>

<Actions for this stage.>

Continue when: <observable exit condition>.

### 3. <Stage>

<Actions for this stage.>

## Branches

- If <condition>, <route or action>.
- If <condition>, <route or action>.

## Recovery

- On <failure>, preserve <evidence or state>, correct <cause>, and resume at <stage>.
- Stop when <safe recovery is impossible without new input or authority>.

## Finish

Complete only when <observable outcome and verification condition>.
