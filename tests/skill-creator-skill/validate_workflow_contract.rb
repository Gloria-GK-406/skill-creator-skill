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

solution = load_yaml(skill.join("assets/solution.yaml"), errors)
errors << "solution does not declare an implementation shape" unless solution["implementation_shape"] == "single"
errors << "solution does not reserve a conditional composition reference" unless solution.key?("composition_ref")

composition_asset = skill.join("assets/composition.yaml")
errors << "missing composition asset" unless composition_asset.file?
if composition_asset.file?
  composition = load_yaml(composition_asset, errors)
  errors << "composition does not identify one coordinator" unless composition.key?("coordinator_id")
  errors << "composition does not define components" unless composition.key?("components")
  errors << "composition does not define edges" unless composition.key?("edges")
  errors << "composition does not define impacted paths" unless composition.key?("paths")
  component = composition.fetch("components", []).first || {}
  errors << "composition components do not declare independent callability" unless component.key?("independently_callable")
  errors << "composition cannot pin reused Skill content" unless component.key?("source_ref") && component.key?("source_sha256")
end

component_evaluation_asset = skill.join("assets/component-evaluation-cases.yaml")
errors << "missing component evaluation asset" unless component_evaluation_asset.file?
if component_evaluation_asset.file?
  component_evaluation = load_yaml(component_evaluation_asset, errors)
  errors << "component evaluation does not declare component scope" unless component_evaluation["suite_scope"] == "component"
  errors << "component evaluation does not bind a component" unless component_evaluation.key?("component_ref")
end

evaluation = load_yaml(skill.join("assets/evaluation-cases.yaml"), errors)
evaluation_case = evaluation.fetch("cases", []).first || {}
errors << "evaluation cases do not bind baseline evidence" unless evaluation_case.key?("baseline_refs")
errors << "evaluation cases do not define an improvement comparison" unless evaluation_case.key?("comparison_condition")

run = load_yaml(skill.join("assets/test-run.yaml"), errors)
observations = run.fetch("observations", {})
errors << "test run does not record Skill execution separately" unless observations.key?("skill_execution")
errors << "test run does not record acceptance separately" unless run.key?("acceptance_assessment")
errors << "test run does not record baseline comparison" unless run.key?("baseline_comparison")
errors << "test run cannot identify root, component, interface, or path scope" unless run.key?("run_scope")
errors << "test run cannot bind a composite manifest" unless run.fetch("candidate", {}).key?("composition_ref")
errors << "test run cannot bind exact component revisions" unless run.fetch("candidate", {}).key?("components")
errors << "test run cannot identify the evaluated component or edge" unless run.fetch("evaluation_case", {}).key?("target_ref")

test_reference = skill.join("references/05-test-candidate.md").read
errors << "candidate test does not require a fresh subagent" unless test_reference.match?(/fresh subagent/i)
errors << "candidate test does not require baseline comparison" unless test_reference.match?(/baseline/i)
errors << "candidate test does not define component-local iteration" unless test_reference.match?(/component/i) && test_reference.match?(/local/i)
errors << "candidate test does not require interface and impacted-path regression" unless test_reference.match?(/interface/i) && test_reference.match?(/impacted path/i)
errors << "candidate test does not require final root regression" unless test_reference.match?(/root evaluation|root regression/i)

diagnosis = skill.join("references/06-diagnose-and-iterate.md").read
errors << "diagnosis does not separate Skill following from baseline improvement" unless diagnosis.match?(/followed the candidate Skill/i) && diagnosis.match?(/baseline/i)
errors << "diagnosis does not route decomposition as a non-rejection transition" unless diagnosis.include?("decomposition-required") && diagnosis.include?("superseded")
errors << "diagnosis does not distinguish component, orchestration, and composition failures" unless diagnosis.include?("component-implementation") && diagnosis.include?("orchestration") && diagnosis.include?("composition-architecture")

solution_result = load_yaml(skill.join("assets/solution-result.yaml"), errors)
errors << "solution result cannot seal a superseded solution" unless solution_result.dig("transition", "reason") == "none"
errors << "solution result cannot identify a successor solution" unless solution_result.dig("transition", "successor_solution_id") == ""
run_refs_by_scope = solution_result.dig("tested_candidate", "run_refs_by_scope") || {}
errors << "solution result does not separate root and scoped evidence" unless %w[root component interface path].all? { |scope| run_refs_by_scope.key?(scope) }

task_result = load_yaml(skill.join("assets/task-result.yaml"), errors)
final_artifact = task_result.fetch("final_artifact", {})
errors << "task result cannot promote either one Skill or a bundle" unless final_artifact["shape"] == "single"
errors << "task result cannot record promoted components" unless final_artifact.key?("components")
accepted_scoped = task_result.dig("selected_solution", "accepted_scoped_run_refs") || {}
errors << "task result does not preserve accepted scoped runs" unless %w[component interface path].all? { |scope| accepted_scoped.key?(scope) }

router = skill.join("SKILL.md").read
errors << "router does not expose composite-candidate instructions" unless router.include?("03a-composite-candidate.md")
errors << "router does not expose composite-evaluation instructions" unless router.include?("04a-composite-evaluation.md")
errors << "missing composite-candidate stage" unless skill.join("references/03a-composite-candidate.md").file?
errors << "missing composite-evaluation stage" unless skill.join("references/04a-composite-evaluation.md").file?

if errors.empty?
  puts "PASS baseline and candidate-test workflow contract"
else
  warn errors.join("\n")
  exit 1
end
