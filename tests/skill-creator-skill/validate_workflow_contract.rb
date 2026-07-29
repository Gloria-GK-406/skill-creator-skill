#!/usr/bin/env ruby

require "pathname"
require "yaml"

root = Pathname(__dir__).join("../..").expand_path
skill = root.join("skills/skill-creator-skill")
entry = skill.join("SKILL.md")
errors = []

def require_fragments(errors, document, fragments)
  text = document.read
  fragments.each do |fragment|
    errors << "#{document.basename} lacks required contract marker #{fragment.inspect}" unless text.include?(fragment)
  end
end

unless entry.file?
  warn "missing SKILL.md"
  exit 1
end

text = entry.read
frontmatter = text[/\A---\s*\n(.*?)\n---\s*\n/m, 1]

if frontmatter.nil?
  errors << "SKILL.md lacks YAML frontmatter"
else
  begin
    metadata = YAML.safe_load(frontmatter, permitted_classes: [], aliases: false)
    errors << "Skill name changed unexpectedly" unless metadata["name"] == "skill-creator-skill"
    description = metadata["description"]
    errors << "description must be a trigger that starts with Use when" unless description&.start_with?("Use when ")
    errors << "frontmatter contains unsupported fields" unless metadata.keys.sort == %w[description name]
  rescue StandardError => e
    errors << "invalid frontmatter YAML: #{e.message}"
  end
end

expected_runtime_refs = %w[
  references/runtime-sdd.md
  references/runtime-standalone.md
]
expected_route_refs = %w[
  references/routes/create.md
  references/routes/iterate.md
]

(expected_runtime_refs + expected_route_refs).each do |relative|
  errors << "SKILL.md does not progressively expose #{relative}" unless text.include?("](#{relative})")
end

route_section = text[/^## Choose One Task Route\s*$.*?(?=^## |\z)/m]
if route_section.nil?
  errors << "SKILL.md lacks the public task-route section"
else
  route_targets = route_section.scan(/\]\((references\/routes\/[^)]+)\)/).flatten
  errors << "public task routes must be exactly create and iterate" unless route_targets == expected_route_refs
end

unexpected_public_lifecycle_refs = text.scan(/\]\((references\/(?:\d|control\/|perspectives\/)[^)]+)\)/).flatten
unless unexpected_public_lifecycle_refs.empty?
  errors << "SKILL.md bypasses route-level progressive disclosure: #{unexpected_public_lifecycle_refs.join(', ')}"
end

create_route = skill.join("references/routes/create.md")
iterate_route = skill.join("references/routes/iterate.md")
controller = skill.join("references/control/staged-iteration.md")
perspective_catalog = skill.join("references/perspectives/00-catalog.md")

require_fragments(errors, create_route, [
  "](../01a-create-need-analysis.md)",
  "](../02-solution-hypothesis.md)",
  "](../02a-skill-template-catalog.md)",
  "](../03-candidate-skill.md)",
  "](../03a-composite-candidate.md)",
  "](../perspectives/00-catalog.md)",
  "](../control/staged-iteration.md)",
  "goal-iteration",
  "optimization-sweep",
  "](../04-evaluation-set.md)",
  "](../05-test-candidate.md)",
  "](../06-diagnose-and-iterate.md)",
  "](../07-close-solution.md)",
  "](../08-finalize-task.md)",
  "](../09-close-without-skill.md)"
])

require_fragments(errors, iterate_route, [
  "](../01b-iterate-problem-analysis.md)",
  "](../perspectives/00-catalog.md)",
  "](../control/staged-iteration.md)",
  "targeted-iteration",
  "`needed`",
  "`not-needed`",
  "`misattributed`",
  "`inconclusive`",
  "](../04-evaluation-set.md)",
  "](../05-test-candidate.md)",
  "](../08-finalize-task.md)"
])

require_fragments(errors, controller, [
  "root objective",
  "accepted baseline",
  "protected behavior",
  "current candidate identity",
  "selected perspective",
  "`needed`",
  "`not-needed`",
  "`misattributed`",
  "`inconclusive`",
  "## Goal-Iteration Mode",
  "## Optimization-Sweep Mode",
  "## Targeted-Iteration Mode",
  "## Integrated Acceptance and Stop Conditions"
])

perspective_refs = %w[
  01-boundary-topology.md
  02-instruction-context.md
  03-runtime-artifacts.md
  04-execution-efficiency.md
  05-evaluation-reliability.md
  06-safety-authority-data.md
  07-tool-interface-environment.md
  08-state-failure-recovery.md
  09-user-interaction-decision.md
  10-output-artifact-fidelity.md
  11-knowledge-sources-freshness.md
  12-observability-diagnosability.md
]

catalog_targets = perspective_catalog.read.scan(/\]\((\d\d-[^)]+\.md)\)/).flatten.uniq.sort
errors << "perspective catalog membership changed unexpectedly" unless catalog_targets == perspective_refs.sort

optimization_section = perspective_catalog.read[/^## Creation Optimization Order\s*$.*?(?=^## |\z)/m]
if optimization_section.nil?
  errors << "perspective catalog lacks the creation optimization order"
else
  optimization_targets = optimization_section.scan(/\]\((\d\d-[^)]+\.md)\)/).flatten
  expected_optimization_targets = %w[
    01-boundary-topology.md
    03-runtime-artifacts.md
    04-execution-efficiency.md
  ]
  errors << "creation optimization order changed unexpectedly" unless optimization_targets == expected_optimization_targets
end
require_fragments(errors, perspective_catalog, [
  "internal dispatch surface",
  "## Correctness Routing",
  "## Creation Optimization Order",
  "Targeted iteration loads only the selected perspective",
  "](../control/staged-iteration.md)"
])

template_catalog = skill.join("references/02a-skill-template-catalog.md")
expected_template_refs = skill.join("assets/skill-templates").glob("*.md").sort.map do |template|
  "../assets/skill-templates/#{template.basename}"
end
catalog_template_targets = template_catalog.read.scan(/\]\((\.\.\/assets\/skill-templates\/[^)]+\.md)\)/).flatten.sort
errors << "template catalog must progressively disclose every template asset" unless catalog_template_targets == expected_template_refs

skill_files = skill.glob("**/SKILL.md").sort
errors << "analysis perspectives must not become independently triggered Skills" unless skill_files == [entry]

skill.glob("{SKILL.md,references/**/*.md}").sort.each do |document|
  document.read.scan(/\[[^\]]+\]\(([^)]+)\)/).flatten.each do |target|
    next if target.match?(/\A(?:https?:|mailto:|#)/)

    resolved = document.dirname.join(target.split("#", 2).first).cleanpath
    unless resolved.to_s.start_with?(skill.to_s + File::SEPARATOR)
      errors << "#{document.relative_path_from(root)} links outside the Skill: #{target}"
      next
    end
    errors << "#{document.relative_path_from(root)} has broken link #{target}" unless resolved.exist?
  end
end

skill.join("assets/skill-templates").glob("*.md").sort.each do |template|
  description = template.read[/^description:\s*(.+)$/, 1]
  errors << "#{template.basename}: description placeholder must start with Use when" unless description&.start_with?("Use when ")
end

if errors.empty?
  puts "PASS Skill two-route architecture and reference contract"
else
  warn errors.join("\n")
  exit 1
end
