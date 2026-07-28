# 来源与快照范围

## 上游来源

- 作者：Matt Pocock
- 仓库：[mattpocock/skills](https://github.com/mattpocock/skills)
- 快照 commit：[`ed37663cc5fbef691ddfecd080dff42f7e7e350d`](https://github.com/mattpocock/skills/commit/ed37663cc5fbef691ddfecd080dff42f7e7e350d)
- 获取日期：2026-07-26
- 许可证：MIT，许可证原文保存在 [LICENSE](LICENSE)

本目录是用于结构研究的固定快照，不是安装目录，不参与 Skill 注册或发布。上游可能继续变化；分析结论只对应上述 commit。

## 选取的 Skill

| Skill | 选取原因 |
| --- | --- |
| [`grill-me`](skills/productivity/grill-me/SKILL.md) | 极薄的用户入口 |
| [`grilling`](skills/productivity/grilling/SKILL.md) | 可复用的交互原语 |
| [`grill-with-docs`](skills/engineering/grill-with-docs/SKILL.md) | 通过组合获得新行为 |
| [`ask-matt`](skills/engineering/ask-matt/SKILL.md) | 面向整组 Skill 的路由器 |
| [`triage`](skills/engineering/triage/SKILL.md) | 状态机、外部操作和渐进披露 |
| [`code-review`](skills/engineering/code-review/SKILL.md) | 多轴独立评审与聚合 |
| [`diagnosing-bugs`](skills/engineering/diagnosing-bugs/SKILL.md) | 强检查点的阶段工作流 |
| [`writing-great-skills`](skills/productivity/writing-great-skills/SKILL.md) | 作者自己的 Skill 编写原则 |

复制时保留了这些 Skill 目录内的全部文件，包括 `agents/openai.yaml`、直接引用的 Markdown 文件和脚本。未复制上游仓库的插件清单、注册配置、CI、站点文档以及与本次结构研究无关的 Skill。
