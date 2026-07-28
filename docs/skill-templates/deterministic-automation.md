# 确定性自动化型模板

适用于已由脚本或程序编码、Agent 主要负责收集参数和解释结果的低自由度任务。模板要保护脚本契约，避免 Agent 临场重写算法。

```markdown
---
name: {automation-skill-name}
description: {State the deterministic operation, supported inputs and outputs, and the prompts that should invoke the bundled script.}
---

# {Skill Title}

Run the bundled automation for {operation} using its documented interface.

## Script Contract

- Entry point: `scripts/{entrypoint}`
- Inputs: {files, values, formats, and constraints}
- Outputs: {files, stdout schema, and exit codes}
- Side effects: {writes, network access, or none}
- Dependencies: {runtime and required packages}

Do not reimplement the script's algorithm in the conversation.

## Prepare Inputs

1. Resolve every input to an explicit value or path.
2. Validate {format, existence, size, encoding, or allowed range}.
3. Protect existing outputs with {no-overwrite default, backup, or explicit confirmation}.
4. Use a dry run when the script supports one and side effects are material.

## Execute

1. Run `{runtime} scripts/{entrypoint} --help` when the interface is unknown or may have changed.
2. Invoke the script with explicit arguments:

   `{runtime} scripts/{entrypoint} {required arguments}`

3. Capture exit status and the output needed for verification.
4. Do not edit or inspect implementation source unless diagnosing a demonstrated failure or the user asks for a change.

## Interpret Results

- Exit `{code}` means {meaning}.
- Output `{field or file}` contains {meaning}.
- Treat partial output after a nonzero exit as incomplete unless the contract states otherwise.

## Verify

- Confirm {output existence and format}.
- Check {domain invariant, checksum, count, or sample}.
- Compare against {expected input/output relationship}.
- Remove temporary artifacts only when ownership and target are unambiguous.

## Failure Handling

- For input errors, correct inputs before rerunning.
- For missing dependencies, report the exact dependency and supported installation path.
- For unexpected script failures, preserve the command, exit status, and concise error evidence before diagnosing.
- Do not silently fall back to an approximate manual method.

## Completion Contract

Return the output location or structured result, the invocation outcome, verification evidence, and any warnings produced by the script.
```

脚本必须实际存在并经过测试。复杂算法和固定格式应留在脚本中；只有参数选择、权限判断和结果解释留在 `SKILL.md`。
