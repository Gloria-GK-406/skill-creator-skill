# 研究与检索型模板

适用于搜索、资料发现、事实核验、文献或产品研究。核心不是“会搜索”，而是形成可追溯的证据链。

```markdown
---
name: {research-skill-name}
description: {State what questions this skill researches, which sources or systems it uses, and when evidence-backed retrieval is required.}
---

# {Skill Title}

Research {domain} questions using traceable evidence and explicit uncertainty.

## Scope and Freshness

- Research: {supported question classes}.
- Exclude: {questions requiring another specialist or unavailable data}.
- Treat {facts likely to change} as time-sensitive and verify them at execution time.

## Frame the Question

1. Restate the decision or claim the research must support.
2. Identify freshness, geography, version, audience, and comparison constraints.
3. Split the question into independently verifiable claims.
4. Ask only for missing information that would change the search strategy or conclusion.

## Source Hierarchy

Prefer sources in this order unless the task justifies an exception:

1. {primary or authoritative source}
2. {official technical or institutional source}
3. {high-quality secondary source}
4. {community evidence used only for experience or discovery}

Do not treat search snippets, unattributed summaries, or repeated claims as independent evidence.

## Retrieval Loop

1. Search broadly enough to identify the correct terminology and source owners.
2. Open the most authoritative candidate sources.
3. Retrieve the exact passages, fields, dates, or records supporting each claim.
4. Search specifically for contradictions, limitations, and newer revisions.
5. Stop when additional retrieval is unlikely to change the answer at the required confidence level.

## Evidence Handling

- Record source, publication or update date, and the claim it supports.
- Distinguish direct evidence from inference.
- Resolve conflicts by comparing authority, recency, methodology, and scope.
- Say what remains unknown when evidence is missing or inconsistent.
- Never invent a citation or imply that an unread source was checked.

## Output Contract

- Lead with the answer or decision-relevant synthesis.
- Place citations next to supported claims.
- Separate established findings, reasonable inferences, and unresolved questions.
- Include comparison criteria when ranking alternatives.
- Report the research cutoff or access limitation when it matters.

## Completion Check

Confirm that every material factual claim has adequate support, sources are appropriate for the domain, freshness requirements are met, and the answer addresses the original decision rather than merely listing findings.
```

具体站点、查询语法和领域来源清单适合放入 `references/`。若 Skill 的重点是对系统执行写操作，应改用工具与 API 操作型模板。
