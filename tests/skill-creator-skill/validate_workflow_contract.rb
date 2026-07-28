#!/usr/bin/env ruby

require "pathname"
require "yaml"

root = Pathname(__dir__).join("../..").expand_path
skill = root.join("skills/skill-creator-skill")
errors = []

def load_yaml(path, errors)
  YAML.safe_load(path.read, permitted_classes: [], aliases: false)
rescue StandardError => e
  errors << "#{path}: invalid YAML: #{e.message}"
  {}
end

baseline_asset = skill.join("assets/baseline-run.yaml")
errors << "missing baseline run asset" unless baseline_asset.file?
if baseline_asset.file?
  baseline_run = load_yaml(baseline_asset, errors)
  errors << "baseline template must default to no Skill loaded" unless baseline_run.dig("execution", "skill_loaded") == false
end

problem = load_yaml(skill.join("assets/skill-problem-content.yaml"), errors)
readiness = problem.fetch("readiness", {})
baseline = problem.fetch("baseline_reproduction", {})
skill_need = problem.fetch("skill_need", {})
errors << "missing readiness.baseline_is_established" unless readiness.key?("baseline_is_established")
errors << "legacy readiness.baseline_is_reproducible is still present" if readiness.key?("baseline_is_reproducible")
errors << "missing readiness.skill_need_is_resolved" unless readiness.key?("skill_need_is_resolved")
errors << "missing baseline_reproduction record" if baseline.empty?
errors << "baseline status must begin as not-attempted" unless baseline["status"] == "not-attempted"
errors << "missing skill_need decision" if skill_need.empty?
errors << "skill need basis must begin unclassified" unless skill_need["basis"] == "unclassified"
errors << "skill need disposition must begin undecided" unless skill_need["disposition"] == "undecided"

router = skill.join("SKILL.md").read
errors << "router does not expose baseline reproduction instructions" unless router.include?("01b-baseline-reproduction.md")
errors << "router does not intercept legacy sealed problems without a baseline decision" unless router.match?(/sealed problem.*baseline_is_established/i)
errors << "router does not route no-skill-needed" unless router.include?("09-close-without-skill.md")
errors << "router completion does not allow no-skill-needed" unless router.match?(/no-skill-needed/i)

baseline_reference = skill.join("references/01b-baseline-reproduction.md")
if baseline_reference.file?
  text = baseline_reference.read
  errors << "baseline stage does not ask whether the failure is reproducible" unless text.match?(/reproducib/i)
  errors << "baseline stage does not forbid loading the candidate Skill" unless text.match?(/without (?:the )?candidate Skill|do not load (?:a |the )?candidate Skill|no candidate Skill loaded/i)
  errors << "baseline stage does not require an independent execution context" unless text.match?(/fresh subagent|independent session/i)
  errors << "baseline stage does not distinguish corrective and normative needs" unless text.include?("corrective") && text.include?("normative")
  errors << "baseline stage does not route insufficient evidence" unless text.include?("collect-more-evidence") && text.include?("no-skill-needed")
end

no_skill_asset = skill.join("assets/no-skill-result.yaml")
errors << "missing no-skill result asset" unless no_skill_asset.file?
if no_skill_asset.file?
  no_skill_result = load_yaml(no_skill_asset, errors)
  errors << "no-skill result has wrong outcome" unless no_skill_result["outcome"] == "no-skill-needed"
end

no_skill_reference = skill.join("references/09-close-without-skill.md")
errors << "missing no-skill close stage" unless no_skill_reference.file?

skill_result = load_yaml(skill.join("assets/task-result.yaml"), errors)
errors << "created-Skill result has no explicit outcome" unless skill_result["outcome"] == "skill-created"

solution_reference = skill.join("references/02-solution-hypothesis.md").read
errors << "solution stage does not require proceed-to-solution" unless solution_reference.include?("proceed-to-solution")

evaluation = load_yaml(skill.join("assets/evaluation-cases.yaml"), errors)
evaluation_case = evaluation.fetch("cases", []).first || {}
errors << "evaluation cases do not bind baseline evidence" unless evaluation_case.key?("baseline_refs")
errors << "evaluation cases do not define an improvement comparison" unless evaluation_case.key?("comparison_condition")

run = load_yaml(skill.join("assets/test-run.yaml"), errors)
observations = run.fetch("observations", {})
errors << "test run does not record Skill execution separately" unless observations.key?("skill_execution")
errors << "test run does not record acceptance separately" unless run.key?("acceptance_assessment")
errors << "test run does not record baseline comparison" unless run.key?("baseline_comparison")

test_reference = skill.join("references/05-test-candidate.md").read
errors << "candidate test does not require a fresh subagent" unless test_reference.match?(/fresh subagent/i)
errors << "candidate test does not require baseline comparison" unless test_reference.match?(/baseline/i)

diagnosis = skill.join("references/06-diagnose-and-iterate.md").read
errors << "diagnosis does not separate Skill following from baseline improvement" unless diagnosis.match?(/followed the candidate Skill/i) && diagnosis.match?(/baseline/i)

if errors.empty?
  puts "PASS baseline and candidate-test workflow contract"
else
  warn errors.join("\n")
  exit 1
end
