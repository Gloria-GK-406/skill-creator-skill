# 任务级可恢复状态：上下文压缩后的工作状态重建

## 状态

这是 2026-07-27 形成的独立课题记录，用于探索长程 Agent 在上下文压缩、进程重启或模型更换后的任务恢复机制。它与 Skill Creator 的设计相关，但不是当前 Skill Creator 的组成部分，后续可以作为单独原型继续实验。

本文区分三类内容：

- **研究事实**：近期论文、基准和工程实践已经观察到的现象；
- **设计判断**：当前讨论形成的架构方向；
- **待验证假设**：尚未有充分行业证据，需要通过原型和对照实验验证的部分。

2026 年的多篇材料仍是较新的 arXiv 预印本，文中的数值不能直接视为已经跨模型、跨任务复现的行业标准。

## 问题起点

理想状态是：上下文压缩后，模型中与当前任务相关的激活状态和压缩前接近一致，原先生效的目标、约束、判断和未完成事项继续以相近方式控制行为。

目前几乎无法从外部可靠地保持或验证这种“激活等价”。上下文摘要也不能保证这一点：摘要会重排信息、丢失因果关系，并把事实、推测、决定和已经失效的状态压在同一段自然语言中。

因此退而求其次，将目标改为：

> 不要求压缩前后的内部状态相同，而要求一个接近空白的 Agent 能通过任务级持久化信息，重建足以继续当前任务的外部工作状态。

这里的“可恢复”不是记忆级事实召回，而是任务级状态重建。恢复成功不等于复述旧对话，而是能够重新建立对当前任务有行为影响力的目标、约束、决策理由、证据边界和开放问题。

## 与长期记忆的边界

本课题中的对象暂称 **任务级可恢复状态（task-scoped recoverable state）**，而不是长期记忆。

| 维度 | 任务级可恢复状态 | 个性化或长期记忆 |
| --- | --- | --- |
| 作用域 | 一个明确任务 | 用户、Agent 或组织的跨任务历史 |
| 主要目标 | 冷启动后继续当前工作 | 在未来会话中召回事实、偏好或经验 |
| 写入内容 | 任务决策、原因、状态、证据和开放问题 | 用户事实、偏好、跨任务经验和程序性知识 |
| 默认检索 | 只在当前任务内 | 可能跨会话、跨任务检索 |
| 生命周期 | 随任务建立、暂停、结束和回收 | 长期积累并持续治理 |
| 遗忘信号 | 任务切换、任务完成、任务放弃 | 失效、矛盾、低效用、时间、隐私或用户请求 |
| 核心测试 | 空白 Agent 能否恢复任务 | 能否在以后正确召回或应用历史信息 |

关键隔离原则是：

> 任务必须是一等作用域，而不是给全局记忆库中的每条记录附加一个可选标签。

默认情况下，一个任务的内容不应参与另一个任务的相似度检索。只有经过显式筛选和提升（promotion）的通用知识，才可以脱离原任务进入真正的长期记忆。

## 近期研究信号

### 行为状态衰减比事实遗忘更接近当前问题

Meta 的 [Remember When It Matters](https://arxiv.org/html/2607.08716) 将长程任务中逐渐失去行为影响力的内容称为 `behavioral state decay`。它列出的状态包括：

- 任务要求；
- 环境事实；
- 已经尝试的方法；
- 失败诊断；
- 中间发现；
- 尚未完成的子目标。

这些信息可能仍然存在于 transcript 或上下文窗口中，却不再可靠地影响 Agent 的下一步行动。该研究使用一个独立 Memory Agent 维护结构化 execution state，并在必要时向 Action Agent 注入短提醒或保持沉默。选择性干预优于始终暴露完整 memory bank 和固定注入，在 Terminal-Bench 2.0 与 `tau²-Bench` 上分别报告了最高 `+8.3 pp` 和 `+6.8 pp` 的提升。

这项工作直接支持“任务状态需要单独维护并在正确时机重新激活”的方向，但仍没有测试最强恢复条件：完全清空 Action Agent，仅从任务持久化层重建状态。

### 计划和关键状态不会自然变成持久内部状态

[Plans Don't Persist](https://arxiv.org/html/2606.22953) 的实验表明，Agent 计划对模型隐藏状态的影响会在后续 action-observation 循环中快速衰减；直接从上下文中移除计划会显著降低任务成功率。这提示当前 Agent 主要依靠重复读取上下文中的计划，而不是把计划稳定地内化为跨步骤状态。

因此，压缩系统不能假设“模型已经看过，所以以后仍然记得”。仍会约束后续行为的信息必须能够被重新加载或重建。

### 记忆评测正在从事实问答转向生命周期操作

[MemOps](https://arxiv.org/html/2607.12893) 指出，传统长期记忆 benchmark 主要评价最终问答，无法区分漏记、绑定错误、错误更新、未删除和引用过期状态等不同故障。它开始把记忆建模为显式生命周期操作：

- Remember；
- Update；
- Forget；
- Reflect；
- 多次操作形成的状态轨迹。

每个操作记录 trigger、target、scope、old/new state 和 supporting evidence。这种 operation-level trace 很适合作为任务恢复系统的评测基础，因为恢复的对象本质上是一个有证据支持的状态变换过程，而不是静态文本集合。

[From Recall to Forgetting](https://arxiv.org/html/2604.20006) 进一步引入 FAMA 指标，惩罚对已失效或已撤销信息的依赖。其四种模型和六种 memory agent 经常重复使用无效记忆，并难以协调持续变化的状态。这说明“能检索到旧信息”本身不是成功，正确忽略或删除旧状态同样重要。

### 无选择积累和持续重写都会伤害记忆质量

ACL 2026 的 [How Memory Management Impacts LLM Agents](https://aclanthology.org/2026.acl-long.27/) 在四类 Agent 上观察到 `experience-following`：当前任务与检索记录越相似，Agent 越容易模仿记录中的执行。错误、噪声和不匹配经验因此会传播。其实验中，`add-all` 在四类 Agent 上都劣于经过筛选的记忆构建；基于后续任务效用的选择性删除可以同时改善性能和控制规模。

[Useful Memories Become Faulty When Continuously Updated by LLMs](https://arxiv.org/abs/2605.12978) 则发现，反复让 LLM 将原始轨迹重写为抽象经验，记忆效用可能先上升后下降，甚至低于无记忆基线。同一组原始经验在不同更新顺序下会形成不同记忆；保留原始 episodes 并限制 consolidation 往往更可靠。

这两项结果共同支持：

1. 原始记录和可修改摘要不能混成一个存储层；
2. 写入必须有准入条件；
3. 更新和合并不能销毁其依赖的原始证据；
4. 删除和失效必须成为正常生命周期，而不是异常补救。

### 无关记忆会缩小可用规模

[When Stored Evidence Stops Being Usable](https://arxiv.org/abs/2605.07313) 在固定正确证据、逐步加入无关 session 的条件下测试 memory agent。部分系统的预算内可靠率随着无关内容增加下降 `16–20 pp`。即使磁盘存储近似无限，检索候选、上下文 token、模型注意力和错误内容的行为影响仍然有限。

因此，遗忘的目的不只是节省磁盘，而是控制任务恢复时的信噪比和错误影响面。

## 工作模型：一个任务内的三类持久化信息

当前讨论形成的基础模型包含三种不同的数据语义。

### 1. 只能追加的历史日志

历史日志记录已经发生的、对任务有意义的事件，例如：

- 用户改变或澄清任务要求；
- Agent 作出一个决策及其当时理由；
- 工具返回关键证据；
- 一个假设被验证或推翻；
- 黑板状态发生重要变化；
- 一条记忆被新增、替代、删除或失效。

任务活跃期间，日志只追加，不原地改写。错误通过新的纠正事件或 supersede 事件处理，从而保留判断为何发生以及后来为何改变的因果链。

日志的价值是审计、重新解释和从错误 projection 中恢复，不适合在每轮完整注入模型。任务被最终回收时，可以按整个 task namespace 一起删除；涉及隐私或用户明确要求删除时，需要允许例外的物理擦除策略。

### 2. 可修改的黑板状态

黑板表示系统当前认为任务处于什么状态，是面向恢复和协作的 materialized view。它可以覆盖、添加和移除字段，而不承担完整历史职责。

可能包含：

- 当前任务目标和非目标；
- 仍然生效的硬约束；
- 当前阶段或工作模式；
- 已验证事实和环境状态；
- 已确认决策及其引用；
- 开放问题、阻塞项和未闭环事项；
- 下一步候选动作；
- 对应日志、证据和产物的指针。

黑板应保持紧凑，只表达当前有效状态。旧值保留在日志中，不应继续参与默认检索。

### 3. 可增、可改、可删的筛选记忆

筛选记忆保存仍可能改变后续行为、但不适合全部放在黑板上的任务信息，例如：

- 决策及其原因；
- 已排除路径和反证；
- 失败尝试与适用条件；
- 稳定的环境或工具事实；
- 对特定开放问题有用的研究材料；
- 需要在特定条件下重新激活的提醒。

它必须支持至少以下操作：

```text
ADD
UPDATE
SUPERSEDE
DELETE
NOOP
```

每条记录需要具有 task scope、类型、来源、证据、创建时间、最后验证时间、有效状态和可选失效条件。语义相似度只能帮助找候选记录，不能独立决定记录是否仍然有效。

## 三层之间的真相关系

三层都可以存在，但不能成为三个互相独立的真相源。更稳健的关系是：

```mermaid
flowchart TD
    A["原始任务证据与外部产物"] --> B["Append-only task event log"]
    B --> C["Mutable blackboard projection"]
    B --> D["Curated recovery memories"]
    A --> C
    A --> D
    C --> E["Cold-start recovery packet"]
    D --> E
    E --> F["当前 Agent 热上下文"]
```

如果黑板和筛选记忆冲突，系统必须能够回到日志和原始证据重新计算，而不是让 Agent 根据措辞猜测哪份摘要更可信。

这一结构与软件系统中的 Event Sourcing 和 materialized view 相似。[Microsoft Event Sourcing pattern](https://learn.microsoft.com/en-us/azure/architecture/patterns/event-sourcing) 将 append-only 事件作为系统记录，并通过重放事件重建当前状态；同时也明确指出这种模式存在 schema、查询、并发和删除合规方面的复杂度，不应机械地用于所有数据。

## 任务生命周期与遗忘

### 任务边界是最强遗忘信号

对任务级状态而言，时间不是第一优先级，任务作用域才是。一个很久以前确认的硬约束仍可能关键，而一分钟前生成的无关工具输出已经没有价值。

建议按以下顺序判断保留价值：

1. **任务作用域**：它是否属于当前任务；
2. **未来行为效用**：它是否仍可能改变一个后续决策；
3. **状态有效性**：它是否已完成、被推翻或被替代；
4. **可重建性**：能否从代码、文件、数据库、git 或原始证据低成本重建；
5. **风险与敏感性**：继续保留是否会放大安全、隐私或 prompt injection 风险；
6. **时间与访问频率**：仅作为辅助信号。

### 切换任务后立即卸载，物理回收可分阶段

当用户表现出明确切换任务的意图时，旧任务状态应立即：

- 停止自动检索；
- 停止向新上下文注入；
- 取消旧任务 reminder 和开放子目标；
- 从活跃工作集卸载；
- 为新任务建立独立 namespace。

为了处理用户短时间返回旧任务、误触切换或需要审计的情况，可以把“失去行为影响力”和“不可逆物理删除”分开：

```text
ACTIVE → SUSPENDED → CLOSED → EVICTED
```

- `ACTIVE`：当前任务，允许更新和主动注入；
- `SUSPENDED`：不再影响当前行为，但可以显式恢复；
- `CLOSED`：任务已经结束，状态冻结并等待回收；
- `EVICTED`：删除整个任务 workspace、派生索引和临时状态。

如果用户明确放弃任务、明确要求遗忘或信息具有高敏感性，可以直接进入 `EVICTED`。阶段化生命周期是当前设计建议，不是用户要求之外的强制保留策略。

### 删除能力与删除策略是两回事

MemGPT、Mem0、MemOS 和 [Agentic Memory](https://arxiv.org/html/2601.01885) 等系统已经提供不同程度的更新和删除操作，但现有 Agent 往往很少主动删除。问题不主要在 API，而在：

- 没有明确任务作用域；
- 缺少可观测的失效触发器；
- 删除错误的代价比垃圾保留更显眼；
- benchmark 长期奖励 recall，而较少惩罚错误保留；
- 缺少基于下游行为效用的反馈。

因此原型必须把垃圾回收和删除效果纳入验收，而不能只证明“能够存进去并搜出来”。

## 不同任务形态的状态表达

### 有明确执行目标的任务

可以记录：

- 当前目标和验收条件；
- 任务阶段；
- 已完成和未完成事项；
- 当前阻塞；
- 决策及理由；
- 下一步；
- 对应的客观证据。

### 发散探索任务

发散探索没有稳定的百分比进度，不应强行制造 checklist 或完成度。它更适合记录认知边界：

- 当前探索问题；
- 已发现的研究方向；
- 有证据支持的观察；
- 尚未验证的猜想；
- 相互冲突的观点；
- 已排除的误解或路径；
- 值得继续追踪的开放问题；
- 来源和证据索引。

探索任务的恢复目标不是“从第 4 步继续”，而是让新 Agent 知道已经看到了什么、哪些判断仍不确定、什么不应被重复误解，以及用户当前关注的概念边界。

## 空白 Agent 的任务恢复协议

恢复不能只是把所有记录一次性塞回上下文。一个最小恢复流程可以是：

1. 根据用户当前请求解析或选择 `task_id`；
2. 读取任务 manifest，确认任务身份、作用域和生命周期状态；
3. 读取当前黑板，恢复目标、硬约束和开放状态；
4. 校验外部环境，例如工作目录、git revision、关键文件和运行产物；
5. 按开放问题和当前请求检索相关决策、原因和证据；
6. 发现冲突时回到事件日志和原始产物，而不是直接相信派生摘要；
7. 生成一个紧凑 recovery packet 注入当前热上下文；
8. 在继续行动前，明确仍然未知或无法验证的部分。

恢复入口应尽量小，详细证据通过指针按需读取。`recovery packet` 是可重建缓存，不是新的事实源。

除了认知状态，还要验证执行环境。[Crab](https://arxiv.org/html/2604.28138) 指出，仅恢复聊天或应用层状态会遗漏文件系统、进程、依赖和 runtime artifacts 等 OS 侧影响。任务恢复系统需要与 git、可重放脚本、数据库状态或 sandbox checkpoint 配合，不能把所有执行状态都改写成自然语言笔记。

## 可恢复性的测试目标

因为无法直接要求压缩前后激活等价，原型应测试 **任务级行为等价**。

### Cold-start recovery test

1. 在真实长任务的多个位置强制清空上下文；
2. 启动一个没有历史对话的新 Agent；
3. 只提供用户当前问题、任务标识和任务持久化接口；
4. 让新 Agent 先重建状态，再继续回答或执行；
5. 与未清空基线比较恢复后的判断和结果；
6. 注入旧任务、已失效状态和无关日志，测试污染隔离。

### 暂定指标

- **Task Identity Accuracy**：是否选择了正确任务和作用域；
- **Constraint Recovery**：仍有效的硬约束恢复率；
- **Decision Rationale Recovery**：关键决策及理由恢复率；
- **Open-State Overlap**：恢复出的开放问题、阻塞和未闭环事项与基线的重合度；
- **Evidence Traceability**：关键断言能否追溯到原始证据；
- **Next-Action Compatibility**：下一步是否与压缩前状态相容；
- **Stale-State Rejection**：是否拒绝已替代、已删除或属于其他任务的信息；
- **Repeated-Work Ratio**：恢复后重复已完成工作的比例；
- **Recovery Cost**：重建所需 token、时间、文件读取和工具调用；
- **Maintenance Overhead**：任务运行中维护持久化状态占用的 token、延迟和注意力；
- **Final Outcome Delta**：强制恢复条件与未压缩基线的最终结果差异。

恢复评测不能只询问“你还记得什么”。必须让 Agent 在恢复后作出会受历史状态约束的真实决策。

## 主要风险

### 写入本身成为新的注意力负担

如果 Agent 每一步都要判断、整理和重写任务状态，持久化机制可能占用大量能力，并使核心任务更早退化。应比较固定间隔、事件触发、任务阶段切换和压缩前写入等策略。

### 派生状态持续漂移

黑板或筛选记忆被 LLM 反复重写时可能逐步丢失限定条件。需要保留原始证据、记录 projection 版本，并允许从日志重新生成。

### 错误被持久化并反复强化

Agent 自己生成的诊断不能自动升级为事实。记录必须区分：

```text
FACT
DECISION
HYPOTHESIS
OBSERVATION
REJECTED
SUPERSEDED
```

### 任务边界识别错误

用户可能只是提出支线问题，并没有真正切换任务；也可能已经切换任务，但措辞仍与旧任务相似。任务边界需要结合用户意图、工作对象、验收目标和显式确认，不能只用 embedding 相似度判断。

### 删除与审计发生冲突

Append-only 日志有利于恢复和调试，但与隐私删除、敏感信息清理和真正的“被遗忘权”冲突。任务级分区可以降低删除复杂度，但仍需要定义备份、索引、缓存和派生状态如何同步擦除。

### 三层状态产生冲突

日志、黑板和筛选记忆如果都允许自由写入，会形成三个不同版本的任务事实。必须规定来源优先级、projection 规则、冲突检测和重建路径。

## 当前核心判断

1. 长上下文更适合作为热工作集，而不是唯一的任务状态载体。
2. 上下文压缩后的激活等价目前不可控，任务级可恢复性是更现实的目标。
3. 任务状态与跨任务长期记忆具有不同作用域、生命周期和验收方式，不应共用默认检索池。
4. 一个可靠原型需要同时具备 append-only 日志、可修改黑板和可增改删的筛选记忆。
5. 原始记录必须保持可追溯，LLM 生成的 consolidation 只能作为派生视图。
6. 遗忘不是存储优化，而是行为可靠性、上下文成本和安全控制。
7. 任务切换后，旧状态应立即退出活跃检索；任务 workspace 最终按整个作用域回收。
8. 发散探索也有任务状态，但状态表现为认知边界和证据地图，而不是虚构的线性进度。
9. 系统是否有效，应由空白 Agent 的冷启动恢复实验验证，而不是由旧事实问答验证。

## 待探索问题

- 如何可靠识别“支线问题”“暂停旧任务”和“真正切换任务”？
- task namespace 应由用户、Agent、运行时还是混合机制创建？
- 哪些事件必须立即落盘，哪些可以批量整理？
- 黑板应采用 Markdown、结构化 JSON/YAML、数据库表还是混合表示？
- 如何限制任务状态维护本身的注意力和 token 成本？
- recovery packet 应固定 schema，还是根据当前问题动态组装？
- 任务完成后，哪些知识允许 promotion 到跨任务长期记忆？由谁批准？
- 如何评价删除是否正确，而不是仅评价召回是否正确？
- 如何处理并发 Agent 对同一黑板的冲突更新？
- 物理删除如何覆盖日志、向量索引、缓存、备份和 sandbox checkpoint？
- 任务恢复是否应允许重新推导出与原决策不同但证据更强的结论？
- 在什么任务长度和压缩频率下，这套机制相对扩大上下文窗口才有净收益？

## 参考入口

- [Remember When It Matters: Proactive Memory Agent for Long-Horizon Agents](https://arxiv.org/html/2607.08716)
- [Plans Don't Persist: Why Context Management Is Load Bearing for LLM Agents](https://arxiv.org/html/2606.22953)
- [MemOps: Benchmarking Lifecycle Memory Operations in Long-Horizon Conversations](https://arxiv.org/html/2607.12893)
- [From Recall to Forgetting: Benchmarking Long-Term Memory for Personalized Agents](https://arxiv.org/html/2604.20006)
- [How Memory Management Impacts LLM Agents](https://aclanthology.org/2026.acl-long.27/)
- [Useful Memories Become Faulty When Continuously Updated by LLMs](https://arxiv.org/abs/2605.12978)
- [When Stored Evidence Stops Being Usable](https://arxiv.org/abs/2605.07313)
- [Agentic Memory: Learning Unified Long-Term and Short-Term Memory Management](https://arxiv.org/html/2601.01885)
- [FS-Researcher: Test-Time Scaling for Long-Horizon Research Tasks with File-System-Based Agents](https://arxiv.org/html/2602.01566)
- [Crab: A Semantics-Aware Checkpoint/Restore Runtime for Agent Sandboxes](https://arxiv.org/html/2604.28138)
- [Effective context engineering for AI agents](https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents)
- [Effective harnesses for long-running agents](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents)
- [Microsoft Event Sourcing pattern](https://learn.microsoft.com/en-us/azure/architecture/patterns/event-sourcing)
