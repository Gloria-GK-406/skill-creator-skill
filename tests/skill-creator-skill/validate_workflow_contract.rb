#!/usr/bin/env ruby

require "pathname"
require "yaml"

root = Pathname(__dir__).join("../..").expand_path
skill = root.join("skills/skill-creator-skill")
entry = skill.join("SKILL.md")
errors = []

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

required_entry_refs = %w[
  references/runtime-sdd.md
  references/runtime-standalone.md
  references/01-problem-definition.md
  references/02-solution-hypothesis.md
  references/05-test-candidate.md
  references/06-diagnose-and-iterate.md
  references/08-finalize-task.md
]

required_entry_refs.each do |relative|
  errors << "SKILL.md does not progressively expose #{relative}" unless text.include?("](#{relative})")
end

skill.glob("{SKILL.md,references/*.md}").sort.each do |document|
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
  puts "PASS Skill metadata and reference contract"
else
  warn errors.join("\n")
  exit 1
end
