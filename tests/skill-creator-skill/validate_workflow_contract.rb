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

def reject_keys(errors, object, label, keys)
  keys.each { |key| errors << "#{label} retains unsupported #{key}" if object.key?(key) }
end

problem = load_yaml(skill.join("assets/skill-problem-content.yaml"), errors)
errors << "problem template must use optimized schema 0.6" unless problem["schema_version"] == "0.6"
errors << "problem template needs one top-level status" unless problem["status"] == "draft"
reject_keys(errors, problem, "problem template", %w[last_updated lifecycle readiness solution_exclusions user_diagnoses problem_hypotheses subjective_terms])
errors << "problem template must retain baseline state" unless problem.key?("baseline")
errors << "problem template must retain the Skill decision" unless problem.key?("skill_decision")
errors << "problem template must distinguish creation from modification without a lifecycle object" unless problem["existing_skills"] == []
errors << "problem template must unify planned and negative cases" unless problem.dig("acceptance", "scenarios") == []
errors << "problem template must not retain a separate negative-trigger collection" if problem.fetch("acceptance", {}).key?("negative_trigger_cases")

baseline = load_yaml(skill.join("assets/baseline-run.yaml"), errors)
errors << "baseline template must use optimized schema 0.2" unless baseline["schema_version"] == "0.2"
errors << "baseline template must default to draft" unless baseline["status"] == "draft"
errors << "baseline template must default to no Skill loaded" unless baseline.dig("execution", "skill_loaded") == false
reject_keys(errors, baseline, "baseline template", %w[run_id started_at completed_at assessment evidence_manifest])
errors << "baseline observation must carry digest-bound artifacts" unless baseline.dig("observation", "artifacts", 0)&.key?("sha256")

solution = load_yaml(skill.join("assets/solution.yaml"), errors)
errors << "solution template must use optimized schema 0.4" unless solution["schema_version"] == "0.4"
errors << "solution must bind problem revision and digest" unless solution.dig("problem_ref", "revision") == 1 && solution.dig("problem_ref", "sha256")
errors << "solution must choose one lifecycle action" unless solution["lifecycle_action"] == "create"
reject_keys(errors, solution, "solution template", %w[problem_sha256 composition_ref additional_info])
errors << "single solution must omit composite-only state" if solution.key?("composition_sha256")

evaluation = load_yaml(skill.join("assets/evaluation-cases.yaml"), errors)
errors << "evaluation template must use optimized schema 0.3" unless evaluation["schema_version"] == "0.3"
reject_keys(errors, evaluation, "evaluation template", %w[suite_id last_updated change_reason])
evaluation_case = evaluation.fetch("cases", []).first || {}
errors << "evaluation case lacks observable pass condition" unless evaluation_case.key?("observable_pass_condition")
errors << "evaluation case lacks comparison condition" unless evaluation_case.key?("comparison_condition")
provided = evaluation_case.fetch("provided_artifacts", []).first || {}
errors << "evaluation artifacts are not digest-bound" unless provided.key?("path") && provided.key?("sha256")

component_evaluation = load_yaml(skill.join("assets/component-evaluation-cases.yaml"), errors)
errors << "component evaluation template must use optimized schema 0.2" unless component_evaluation["schema_version"] == "0.2"
errors << "component evaluation must use one scope" unless component_evaluation["scope"] == "component"
errors << "component evaluation must use one target_ref" unless component_evaluation["target_ref"] == "<component-id>"
reject_keys(errors, component_evaluation, "component evaluation", %w[suite_id suite_scope last_updated component_ref edge_id path_id change_reason])

composition = load_yaml(skill.join("assets/composition.yaml"), errors)
errors << "composition template must use optimized schema 0.2" unless composition["schema_version"] == "0.2"
reject_keys(errors, composition, "composition template", %w[composition_id revision problem_ref solution_id coordinator_id change_reason])
component = composition.fetch("components", []).first || {}
errors << "composition needs coordinator role as its only coordinator source" unless component["role"] == "coordinator"
reject_keys(errors, component, "composition component", %w[independently_callable skill_path depends_on evaluation_ref source_ref source_sha256])
edge = composition.fetch("edges", []).first || {}
errors << "edge must state invalid transfer behavior" unless edge.key?("invalid_transfer_behavior")
errors << "edge evaluation path must be derived" if edge.key?("evaluation_ref")
path = composition.fetch("paths", []).first || {}
errors << "path evaluation path must be derived" if path.key?("evaluation_ref")

run = load_yaml(skill.join("assets/test-run.yaml"), errors)
errors << "test-run template must use optimized schema 0.4" unless run["schema_version"] == "0.4"
errors << "test run must default to draft" unless run["status"] == "draft"
errors << "test run must identify one scope" unless run["scope"] == "root"
reject_keys(errors, run, "test-run template", %w[run_id run_scope started_at completed_at problem_ref evaluation_case acceptance_assessment baseline_comparison])
candidate = run.fetch("candidate", {})
errors << "candidate manifest missing" unless candidate.fetch("file_manifest", []).first&.key?("sha256")
reject_keys(errors, candidate, "single candidate", %w[shape composition_ref components])
errors << "test run must bind a complete evaluation snapshot" unless run.dig("evaluation", "snapshot", "path") && run.dig("evaluation", "snapshot", "sha256")
artifact = run.dig("observation", "artifacts", 0) || {}
errors << "test output artifact is not digest-bound" unless artifact.key?("path") && artifact.key?("sha256")
errors << "test run must separate Skill execution" unless run.dig("assessment", "skill_execution")
errors << "test run must separate acceptance" unless run.dig("assessment", "acceptance")
errors << "test run must separate baseline comparison" unless run.dig("assessment", "comparison")
errors << "test run cannot route decomposition" unless run.dig("verdict", "route") == "none" && skill.join("assets/test-run.yaml").read.include?("decomposition-required")

solution_result = load_yaml(skill.join("assets/solution-result.yaml"), errors)
errors << "solution result must use optimized schema 0.4" unless solution_result["schema_version"] == "0.4"
reject_keys(errors, solution_result, "solution result", %w[closed_at problem_ref lifecycle evidence_refs])
run_ref = solution_result.dig("tested_candidate", "runs", "root", 0) || {}
errors << "solution result run refs need path and digest" unless run_ref.key?("path") && run_ref.key?("sha256")
errors << "solution result must not duplicate baseline comparison refs" if solution_result.dig("tested_candidate", "baseline_comparison_refs")
errors << "non-superseded result must omit transition" if solution_result.key?("transition")

task_result = load_yaml(skill.join("assets/task-result.yaml"), errors)
errors << "task result must use optimized schema 0.4" unless task_result["schema_version"] == "0.4"
reject_keys(errors, task_result, "task result", %w[problem_id completed_at selected_solution acceptance_evidence lifecycle])
attempt_ref = task_result.dig("attempts", 0, "result") || {}
errors << "task attempt result needs path and digest" unless attempt_ref.key?("path") && attempt_ref.key?("sha256")
errors << "final artifact needs source digest" unless task_result.dig("artifact", "source", "sha256")

no_skill = load_yaml(skill.join("assets/no-skill-result.yaml"), errors)
errors << "no-Skill result must use optimized schema 0.2" unless no_skill["schema_version"] == "0.2"
reject_keys(errors, no_skill, "no-Skill result", %w[problem_id completed_at decision lifecycle])
errors << "no-Skill result must keep reconsider conditions" unless no_skill.key?("reconsider_when")

router = skill.join("SKILL.md").read
errors << "router does not derive problem readiness" unless router.include?("validate_workspace.rb") && router.match?(/derived readiness/i)
errors << "router does not recognize legacy workspaces" unless router.match?(/supported legacy/i)

router_description = router[/^description:\s*(.+)$/, 1]
errors << "Creator description must be trigger-only and start with Use when" unless router_description&.start_with?("Use when ")

skill.join("assets/skill-templates").glob("*.md").sort.each do |template|
  description = template.read[/^description:\s*(.+)$/, 1]
  unless description&.start_with?("Use when ")
    errors << "#{template.basename}: generated description placeholder must start with Use when"
  end
end

validator = skill.join("scripts/validate_workspace.rb")
errors << "missing workspace instance validator" unless validator.file?

if errors.empty?
  puts "PASS optimized Creator schema contract"
else
  warn errors.join("\n")
  exit 1
end
