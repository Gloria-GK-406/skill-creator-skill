# Skill 模板骨干目录

## 目的

本目录用于比较不同 Skill 执行类型所需的最小骨干。这里不提供一个运行时共享的“万能骨架”，也不要求生成后的 Skill 继承或引用公共模板。每份模板都能独立成为 `SKILL.md` 的起点。

这些文件是设计实验稿，不是已定版规范。后续可将确认有效的模板整体移入 Skill Creator 的 `references/` 或 `resources/`，由创建流程按类型选择并实例化。

## 模板选择

优先按“正确性主要由什么保证”选择主模板，而不是按业务主题选择：

| 类型 | 正确性主要来自 | 模板 |
| --- | --- | --- |
| 知识与指导 | 原则、边界和情境判断 | [knowledge-guidance.md](knowledge-guidance.md) |
| 研究与检索 | 来源质量、证据链和不确定性处理 | [research-retrieval.md](research-retrieval.md) |
| 交互澄清与辅导 | 高信息量提问和稳定的会话状态 | [interactive-clarification.md](interactive-clarification.md) |
| 工作流与方法论 | 有序阶段、检查点和完成证据 | [workflow-methodology.md](workflow-methodology.md) |
| 工具与 API 操作 | 权限边界、调用顺序和写后验证 | [tool-api-operator.md](tool-api-operator.md) |
| 确定性自动化 | 固定输入输出契约和可重复脚本执行 | [deterministic-automation.md](deterministic-automation.md) |
| 产物创建与编辑 | 格式契约、源文件保真和渲染检查 | [artifact-builder-editor.md](artifact-builder-editor.md) |
| 审核与评估 | 明确基线、证据化发现和裁决规则 | [review-evaluation.md](review-evaluation.md) |
| 路由与状态机 | 状态识别、转移规则和子流程协议 | [router-state-machine.md](router-state-machine.md) |
| 元能力与生命周期 | 对另一类能力对象进行创建、更新和验证 | [meta-lifecycle.md](meta-lifecycle.md) |

## 选择规则

1. 先识别 Skill 的主要失败模式。
2. 选择能直接约束该失败模式的一份主模板。
3. 删除不适用章节，再填充领域内容。
4. 复合型 Skill 可以从其他模板借用少量章节，但不要把多个完整模板机械拼接。
5. 当两个流程具有不同触发条件、权限或完成标准时，优先拆成多个 Skill，并由路由型 Skill 编排。

“确定性自动化”与“工具/API 操作”相邻，但单独保留：前者的正确性通常来自稳定脚本契约和低自由度执行，后者的难点通常是动态选择工具、处理外部状态和控制副作用。

“元能力与生命周期”也可能组合交互、编写和评估，但其操作对象是另一个 Skill，且必须显式处理新建、局部修改、重写、拆分、合并和不修改等生命周期决策，因此值得保留独立模板。

## 模板约定

- 每份文件内的代码块都是一份完整、自包含的 `SKILL.md` 骨干。
- `{...}` 表示创建时必须替换或删除的占位内容。
- 模板只创建有实际内容的 `scripts/`、`references/`、`assets/` 和 `agents/`。
- `SKILL.md` 保留每次执行都需要的规则；条件性知识才移入 `references/`。
- 模板不包含注册、发布或 CI 假设。
- 生成后仍需使用真实触发样例、相邻负例和代表性任务验证行为。
