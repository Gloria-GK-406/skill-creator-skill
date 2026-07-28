# 产物创建与编辑型模板

适用于文档、演示文稿、表格、网站、图像或其他文件产物。核心是明确交付格式、保留源文件结构并通过渲染或解析验证结果。

```markdown
---
name: {artifact-skill-name}
description: {State which artifact formats this skill creates or edits, supported modes, and the user intents that should trigger it.}
---

# {Skill Title}

Create or edit {artifact type} while preserving required structure, style, and usability.

## Supported Modes

- Create: build a new artifact from {brief, data, or template}.
- Edit: modify an existing artifact without unnecessary restyling or loss.
- Inspect: analyze the real artifact when the request is read-only.

Do not substitute a plain-text summary when the user requested modification of the actual file.

## Inputs and Output Contract

Resolve:

- source files and authoritative content;
- output format and destination;
- audience, purpose, and quality bar;
- template, brand, accessibility, and compatibility constraints;
- elements that must remain unchanged.

Use `assets/{template-or-asset}` only when {condition}. Read `references/{format-guidance}.md` only when {condition}.

## Create Workflow

1. Convert the brief into a content and layout plan.
2. Choose the approved template or establish a coherent visual system.
3. Generate the native artifact with appropriate libraries or tools.
4. Render or open the result for inspection.
5. Iterate on observed content, layout, and accessibility defects.

## Edit Workflow

1. Inspect the source artifact's structure, styles, relationships, and reusable components.
2. Identify the smallest set of required changes.
3. Preserve unrelated content, formatting, formulas, metadata, and editability.
4. Save to {output behavior: new file or explicitly authorized overwrite}.
5. Render or reopen the produced file and compare it with the request.

## Quality Checks

- Content: correct, complete, and appropriate for the audience.
- Structure: valid, editable, and compatible with the target application.
- Visuals: no clipping, overlap, broken assets, or accidental style drift.
- Accessibility: {contrast, alt text, reading order, labels, or format-specific checks}.
- Provenance: distinguish supplied content, generated content, and licensed assets when relevant.

## Delivery

Provide the actual artifact, its location, a concise summary of changes, and any known compatibility or fidelity limitations. Do not claim visual quality without inspecting a rendered or opened result when rendering is available.

## Completion Check

Confirm that the requested artifact exists in the required native format, all requested changes are present, protected content remains intact, and the latest saved result has passed the applicable structural and visual checks.
```

每种文件格式可能需要专用脚本和 reference。若创建与编辑的验证方式差异过大，应拆成两个 Skill，而不是继续扩大分支。
