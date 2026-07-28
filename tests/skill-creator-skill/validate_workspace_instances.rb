#!/usr/bin/env ruby

require "digest"
require "fileutils"
require "open3"
require "pathname"
require "tmpdir"
require "yaml"

root = Pathname(__dir__).join("../..").expand_path
validator = root.join("skills/skill-creator-skill/scripts/validate_workspace.rb")

def write_yaml(path, value)
  path.dirname.mkpath
  path.write(YAML.dump(value))
end

def digest(path)
  Digest::SHA256.file(path).hexdigest
end

def seal(path)
  path.sub_ext(".sha256").write("#{digest(path)}  #{path.basename}\n")
end

def run_validator(validator, task)
  Open3.capture3("ruby", validator.to_s, task.to_s)
end

abort "missing validator under test: #{validator}" unless validator.file?

Dir.mktmpdir("creator-workspace-") do |dir|
  task = Pathname(dir).join("schema-review")
  task.mkpath

  request = task.join("baseline/run-001/artifacts/request.md")
  output = task.join("baseline/run-001/artifacts/output.md")
  request.dirname.mkpath
  request.write("Design a schema")
  output.write("schema_version: 1\nextra_metadata: true\n")
  baseline = {
    "schema_version" => "0.2",
    "status" => "sealed",
    "source" => {"claim" => "repeatable", "user_ref" => "user-turn-001"},
    "case" => {"request" => "artifacts/request.md", "claimed_failure" => "Adds unused fields"},
    "execution" => {"mode" => "fresh-subagent", "skill_loaded" => false, "model" => "test-agent", "tools" => [], "conditions" => []},
    "observation" => {
      "actions" => ["Produced a schema"],
      "summary" => "Added an unused metadata field",
      "artifacts" => [
        {"kind" => "request", "path" => "artifacts/request.md", "sha256" => digest(request)},
        {"kind" => "output", "path" => "artifacts/output.md", "sha256" => digest(output)}
      ]
    },
    "outcome" => "reproduced",
    "notes" => ""
  }
  baseline_path = task.join("baseline/run-001/baseline-run.yaml")
  write_yaml(baseline_path, baseline)
  seal(baseline_path)

  problem = {
    "schema_version" => "0.6",
    "problem_id" => "schema-review",
    "revision" => 1,
    "status" => "sealed",
    "confirmation_ref" => "user-turn-001",
    "existing_skills" => [],
    "objective" => {"outcome" => "Create lean schemas", "value" => "Reduce noise", "preferences" => []},
    "scope" => {"applies_to" => ["schema design"], "includes" => ["review"], "excludes" => []},
    "behavior" => {"baseline" => "Adds unused fields", "desired" => "Keeps consumed fields", "dominant_gap" => "Unsupported structure"},
    "baseline" => {"claim" => "repeatable", "status" => "reproduced", "runs" => [{"path" => "baseline/run-001/baseline-run.yaml", "sha256" => digest(baseline_path), "outcome" => "reproduced"}], "evidence_refs" => ["case-001"], "limits" => []},
    "skill_decision" => {"basis" => "corrective", "disposition" => "proceed-to-solution", "rationale" => "A reproduced gap exists."},
    "evidence" => [{"id" => "case-001", "kind" => "failure", "source_ref" => "sample", "context" => "schema request", "observation" => "extra fields", "judgment" => "rejected"}],
    "constraints" => {"environment" => [], "safety" => [], "compatibility" => [], "protected_behavior" => []},
    "acceptance" => {"scenarios" => [{"id" => "scenario-001", "kind" => "representative", "context" => "simple schema", "expected" => "only consumed fields"}], "criteria" => [{"id" => "criterion-001", "scenario_refs" => ["scenario-001"], "condition" => "No unused fields", "method" => "inspect"}], "regression_refs" => []},
    "open_questions" => []
  }
  problem_path = task.join("skill-problem-content.yaml")
  write_yaml(problem_path, problem)
  seal(problem_path)

  stdout, stderr, status = run_validator(validator, task)
  abort "valid current workspace failed: #{stdout}#{stderr}" unless status.success? && stdout.include?("VALID current workspace")

  problem["existing_skills"] = ["/tmp/existing-skill"]
  baseline["execution"]["skill_loaded"] = true
  write_yaml(baseline_path, baseline)
  seal(baseline_path)
  problem["baseline"]["runs"][0]["sha256"] = digest(baseline_path)
  write_yaml(problem_path, problem)
  seal(problem_path)
  stdout, stderr, status = run_validator(validator, task)
  abort "valid existing-Skill baseline failed: #{stdout}#{stderr}" unless status.success?

  problem["existing_skills"] = []
  baseline["execution"]["skill_loaded"] = false
  write_yaml(baseline_path, baseline)
  seal(baseline_path)
  problem["baseline"]["runs"][0]["sha256"] = digest(baseline_path)
  write_yaml(problem_path, problem)
  seal(problem_path)

  evaluation_input = task.join("evaluation/artifacts/input.txt")
  evaluation_input.dirname.mkpath
  evaluation_input.write("design a lean schema")
  evaluation_case = {
    "id" => "eval-001",
    "kind" => "representative",
    "source_ref" => "scenario-001",
    "request" => "Design a lean schema",
    "provided_artifacts" => [{"path" => "evaluation/artifacts/input.txt", "sha256" => digest(evaluation_input)}],
    "baseline_refs" => [{"path" => "baseline/run-001/baseline-run.yaml", "sha256" => digest(baseline_path)}],
    "observable_pass_condition" => "Only consumed fields remain",
    "comparison_condition" => "Improve from the baseline",
    "protected_behavior" => []
  }
  negative_evaluation_case = {
    "id" => "eval-002",
    "kind" => "negative-trigger",
    "source_ref" => "scenario-001",
    "request" => "Explain schema design without creating a Skill",
    "provided_artifacts" => [],
    "baseline_refs" => [],
    "observable_pass_condition" => "The Skill does not activate",
    "comparison_condition" => "Normal unrelated behavior is preserved",
    "protected_behavior" => []
  }
  evaluation = {
    "schema_version" => "0.3",
    "revision" => 1,
    "status" => "ready",
    "problem_ref" => {"revision" => 1, "sha256" => digest(problem_path)},
    "cases" => [evaluation_case]
  }
  evaluation_path = task.join("evaluation/cases.yaml")
  write_yaml(evaluation_path, evaluation)
  seal(evaluation_path)

  solution = {
    "schema_version" => "0.4",
    "solution_id" => "solution-001",
    "status" => "sealed",
    "problem_ref" => {"revision" => 1, "sha256" => digest(problem_path)},
    "core_problem_hypothesis" => "The Agent treats background as fields",
    "solution_hypothesis" => "Gate fields by consumers",
    "lifecycle_action" => "create",
    "implementation_shape" => "single",
    "skill_template" => "workflow-methodology"
  }
  solution_path = task.join("solution-001/solution.yaml")
  write_yaml(solution_path, solution)
  seal(solution_path)

  run_dir = task.join("solution-001/results/run-001")
  candidate_skill = run_dir.join("candidate-snapshot/SKILL.md")
  candidate_skill.dirname.mkpath
  candidate_skill.write("---\nname: lean-schema\ndescription: Design lean schemas.\n---\n\n# Lean Schema\n")
  snapshot = evaluation_case.dup
  snapshot_path = run_dir.join("evaluation-case.yaml")
  write_yaml(snapshot_path, snapshot)
  run_output = run_dir.join("artifacts/output.md")
  run_output.dirname.mkpath
  run_output.write("field: value\n")
  candidate_manifest = [{"path" => "SKILL.md", "sha256" => digest(candidate_skill)}]
  run = {
    "schema_version" => "0.4",
    "status" => "sealed",
    "scope" => "root",
    "solution_ref" => {"solution_id" => "solution-001", "sha256" => digest(solution_path)},
    "candidate" => {"revision" => 1, "snapshot_path" => "candidate-snapshot/", "file_manifest" => candidate_manifest},
    "evaluation" => {"target_ref" => "root", "snapshot" => {"path" => "evaluation-case.yaml", "sha256" => digest(snapshot_path)}},
    "environment" => {"model" => "test-agent", "tools" => [], "conditions" => []},
    "observation" => {"actions" => ["Produced a lean schema"], "summary" => "One field", "artifacts" => [{"kind" => "output", "path" => "artifacts/output.md", "sha256" => digest(run_output)}]},
    "assessment" => {
      "skill_execution" => {"activated" => "yes", "followed" => "yes", "evidence_refs" => ["artifacts/output.md"]},
      "acceptance" => {"outcome" => "met", "evidence_refs" => ["artifacts/output.md"], "notes" => ""},
      "comparison" => {"baseline_refs" => [{"path" => "baseline/run-001/baseline-run.yaml", "sha256" => digest(baseline_path)}], "outcome" => "improved", "evidence_refs" => ["artifacts/output.md"], "notes" => ""}
    },
    "verdict" => {"outcome" => "passed", "route" => "none", "evidence_refs" => ["artifacts/output.md"], "notes" => ""}
  }
  run_path = run_dir.join("test-run.yaml")
  write_yaml(run_path, run)
  seal(run_path)

  solution_result = {
    "schema_version" => "0.4",
    "solution_id" => "solution-001",
    "verdict" => "accepted",
    "solution_ref" => {"sha256" => digest(solution_path)},
    "tested_candidate" => {"revision" => 1, "runs" => {"root" => [{"path" => "results/run-001/test-run.yaml", "sha256" => digest(run_path)}]}, "file_manifest" => candidate_manifest},
    "failure_class" => "none",
    "conclusion" => "The candidate passed",
    "preserved_findings" => [],
    "lessons_for_next_solution" => [],
    "known_limits" => []
  }
  solution_result_path = task.join("solution-001/result.yaml")
  write_yaml(solution_result_path, solution_result)
  seal(solution_result_path)

  promoted_skill = task.join("skill/SKILL.md")
  promoted_skill.dirname.mkpath
  FileUtils.cp(candidate_skill, promoted_skill)
  task_result = {
    "schema_version" => "0.4",
    "outcome" => "skill-created",
    "problem_ref" => {"revision" => 1, "sha256" => digest(problem_path)},
    "attempts" => [{"solution_id" => "solution-001", "verdict" => "accepted", "result" => {"path" => "solution-001/result.yaml", "sha256" => digest(solution_result_path)}}],
    "accepted_solution" => {"solution_id" => "solution-001", "solution_sha256" => digest(solution_path)},
    "artifact" => {"shape" => "single", "path" => "skill/", "source" => {"path" => "solution-001/results/run-001/test-run.yaml", "sha256" => digest(run_path)}, "file_manifest" => [{"path" => "SKILL.md", "sha256" => digest(promoted_skill)}]},
    "known_limits" => [],
    "remaining_uncertainty" => []
  }
  task_result_path = task.join("result.yaml")
  write_yaml(task_result_path, task_result)
  seal(task_result_path)

  stdout, stderr, status = run_validator(validator, task)
  abort "valid evidence chain failed: #{stdout}#{stderr}" unless status.success?

  %w[solution_ref candidate evaluation environment observation assessment verdict].each do |section|
    original_section = run[section]
    run[section] = "not-a-mapping"
    write_yaml(run_path, run)
    seal(run_path)
    stdout, stderr, status = run_validator(validator, task)
    abort "malformed run #{section} was accepted" if status.success?
    diagnostic = "#{stdout}#{stderr}"
    abort "malformed #{section} produced an internal stack trace: #{diagnostic}" if diagnostic.include?("from ") || diagnostic.include?("TypeError")
    abort "missing malformed #{section} diagnostic" unless diagnostic.match?(/#{section}: expected mapping/i)
    run[section] = original_section
  end
  original_snapshot = run.dig("evaluation", "snapshot")
  run["evaluation"]["snapshot"] = "not-a-mapping"
  write_yaml(run_path, run)
  seal(run_path)
  stdout, stderr, status = run_validator(validator, task)
  abort "malformed evaluation.snapshot was accepted" if status.success?
  diagnostic = "#{stdout}#{stderr}"
  abort "malformed evaluation.snapshot produced an internal stack trace: #{diagnostic}" if diagnostic.include?("from ") || diagnostic.include?("TypeError")
  abort "missing malformed evaluation.snapshot diagnostic" unless diagnostic.match?(/evaluation\.snapshot: expected mapping/i)
  run["evaluation"]["snapshot"] = original_snapshot
  write_yaml(run_path, run)
  seal(run_path)

  task_result["attempts"][0]["readiness"] = true
  task_result["attempts"][0]["result"]["sha256"] = digest(solution_result_path)
  task_result["artifact"]["source"]["sha256"] = digest(run_path)
  write_yaml(task_result_path, task_result)
  seal(task_result_path)
  stdout, stderr, status = run_validator(validator, task)
  abort "unsupported derived state in result attempt was accepted" if status.success?
  abort "missing result attempt field diagnostic" unless "#{stdout}#{stderr}".match?(/result\.attempts\[0\].*unsupported field readiness/i)
  task_result["attempts"][0].delete("readiness")
  write_yaml(task_result_path, task_result)
  seal(task_result_path)

  candidate_extra = run_dir.join("candidate-snapshot/UNDECLARED.md")
  candidate_extra.write("undeclared candidate content\n")
  stdout, stderr, status = run_validator(validator, task)
  abort "candidate snapshot with undeclared file was accepted" if status.success?
  abort "missing candidate manifest completeness diagnostic" unless "#{stdout}#{stderr}".match?(/manifest.*undeclared|undeclared.*manifest/i)
  candidate_extra.delete

  promoted_extra = task.join("skill/UNDECLARED.md")
  promoted_extra.write("undeclared promoted content\n")
  stdout, stderr, status = run_validator(validator, task)
  abort "promoted artifact with undeclared file was accepted" if status.success?
  abort "missing promoted manifest completeness diagnostic" unless "#{stdout}#{stderr}".match?(/manifest.*undeclared|undeclared.*manifest/i)
  promoted_extra.delete

  evaluation["status"] = "banana"
  write_yaml(evaluation_path, evaluation)
  seal(evaluation_path)
  stdout, stderr, status = run_validator(validator, task)
  abort "invalid evaluation lifecycle status was accepted" if status.success?
  abort "missing evaluation status diagnostic" unless "#{stdout}#{stderr}".match?(/evaluation.*status/i)
  evaluation["status"] = "ready"
  write_yaml(evaluation_path, evaluation)
  seal(evaluation_path)

  foreign_dir = task.join("foreign-run")
  FileUtils.cp_r(run_dir, foreign_dir)
  foreign_run_path = foreign_dir.join("test-run.yaml")
  solution_result["tested_candidate"]["runs"]["root"] << {"path" => "../foreign-run/test-run.yaml", "sha256" => digest(foreign_run_path)}
  write_yaml(solution_result_path, solution_result)
  seal(solution_result_path)
  task_result["attempts"][0]["result"]["sha256"] = digest(solution_result_path)
  write_yaml(task_result_path, task_result)
  seal(task_result_path)
  stdout, stderr, status = run_validator(validator, task)
  abort "solution result citing a run outside its solution was accepted" if status.success?
  abort "missing cross-solution run diagnostic" unless "#{stdout}#{stderr}".match?(/run.*outside|run.*solution/i)
  solution_result["tested_candidate"]["runs"]["root"].pop
  write_yaml(solution_result_path, solution_result)
  seal(solution_result_path)
  task_result["attempts"][0]["result"]["sha256"] = digest(solution_result_path)
  write_yaml(task_result_path, task_result)
  seal(task_result_path)
  FileUtils.rm_r(foreign_dir)

  solution_result["tested_candidate"]["composition_sha256"] = "0" * 64
  write_yaml(solution_result_path, solution_result)
  seal(solution_result_path)
  task_result["attempts"][0]["result"]["sha256"] = digest(solution_result_path)
  write_yaml(task_result_path, task_result)
  seal(task_result_path)
  stdout, stderr, status = run_validator(validator, task)
  abort "single solution result with composite-only state was accepted" if status.success?
  abort "missing solution-result shape diagnostic" unless "#{stdout}#{stderr}".match?(/single result.*composite/i)
  solution_result["tested_candidate"].delete("composition_sha256")
  write_yaml(solution_result_path, solution_result)
  seal(solution_result_path)
  task_result["attempts"][0]["result"]["sha256"] = digest(solution_result_path)
  write_yaml(task_result_path, task_result)
  seal(task_result_path)

  task_result["artifact"]["composition_sha256"] = "0" * 64
  write_yaml(task_result_path, task_result)
  seal(task_result_path)
  stdout, stderr, status = run_validator(validator, task)
  abort "single promoted artifact with composite-only state was accepted" if status.success?
  abort "missing task-result shape diagnostic" unless "#{stdout}#{stderr}".match?(/single artifact.*composition/i)
  task_result["artifact"].delete("composition_sha256")
  write_yaml(task_result_path, task_result)
  seal(task_result_path)

  run["assessment"]["acceptance"]["evidence_refs"] = ["artifacts/missing.md"]
  write_yaml(run_path, run)
  seal(run_path)
  solution_result["tested_candidate"]["runs"]["root"][0]["sha256"] = digest(run_path)
  write_yaml(solution_result_path, solution_result)
  seal(solution_result_path)
  task_result["attempts"][0]["result"]["sha256"] = digest(solution_result_path)
  task_result["artifact"]["source"]["sha256"] = digest(run_path)
  write_yaml(task_result_path, task_result)
  seal(task_result_path)
  stdout, stderr, status = run_validator(validator, task)
  abort "run with unresolved assessment evidence was accepted" if status.success?
  abort "missing assessment evidence diagnostic" unless "#{stdout}#{stderr}".match?(/unresolved evidence/i)
  run["assessment"]["acceptance"]["evidence_refs"] = ["artifacts/output.md"]
  write_yaml(run_path, run)
  seal(run_path)
  solution_result["tested_candidate"]["runs"]["root"][0]["sha256"] = digest(run_path)
  write_yaml(solution_result_path, solution_result)
  seal(solution_result_path)
  task_result["attempts"][0]["result"]["sha256"] = digest(solution_result_path)
  task_result["artifact"]["source"]["sha256"] = digest(run_path)
  write_yaml(task_result_path, task_result)
  seal(task_result_path)

  negative_run_dir = task.join("solution-001/results/run-003")
  evaluation["cases"] << negative_evaluation_case
  write_yaml(evaluation_path, evaluation)
  seal(evaluation_path)
  stdout, stderr, status = run_validator(validator, task)
  abort "accepted solution omitting a ready root case was accepted" if status.success?
  abort "missing root case-coverage diagnostic" unless "#{stdout}#{stderr}".match?(/lacks a passing root run.*eval-002/i)
  negative_skill = negative_run_dir.join("candidate-snapshot/SKILL.md")
  negative_skill.dirname.mkpath
  FileUtils.cp(candidate_skill, negative_skill)
  negative_snapshot = negative_run_dir.join("evaluation-case.yaml")
  write_yaml(negative_snapshot, negative_evaluation_case)
  negative_output = negative_run_dir.join("artifacts/output.md")
  negative_output.dirname.mkpath
  negative_output.write("Normal unrelated answer\n")
  negative_run = Marshal.load(Marshal.dump(run))
  negative_run["candidate"]["file_manifest"] = [{"path" => "SKILL.md", "sha256" => digest(negative_skill)}]
  negative_run["evaluation"] = {"target_ref" => "root", "snapshot" => {"path" => "evaluation-case.yaml", "sha256" => digest(negative_snapshot)}}
  negative_run["observation"] = {"actions" => ["Answered normally"], "summary" => "Skill did not activate", "artifacts" => [{"kind" => "output", "path" => "artifacts/output.md", "sha256" => digest(negative_output)}]}
  negative_run["assessment"] = {
    "skill_execution" => {"activated" => "no", "followed" => "not-applicable", "evidence_refs" => ["artifacts/output.md"]},
    "acceptance" => {"outcome" => "met", "evidence_refs" => ["artifacts/output.md"], "notes" => ""},
    "comparison" => {"baseline_refs" => [], "outcome" => "preserved", "evidence_refs" => ["artifacts/output.md"], "notes" => ""}
  }
  negative_run["verdict"] = {"outcome" => "passed", "route" => "none", "evidence_refs" => ["artifacts/output.md"], "notes" => ""}
  negative_run_path = negative_run_dir.join("test-run.yaml")
  write_yaml(negative_run_path, negative_run)
  seal(negative_run_path)
  solution_result["tested_candidate"]["runs"]["root"] << {"path" => "results/run-003/test-run.yaml", "sha256" => digest(negative_run_path)}
  write_yaml(solution_result_path, solution_result)
  seal(solution_result_path)
  task_result["attempts"][0]["result"]["sha256"] = digest(solution_result_path)
  write_yaml(task_result_path, task_result)
  seal(task_result_path)
  stdout, stderr, status = run_validator(validator, task)
  abort "honest negative-trigger pass was rejected: #{stdout}#{stderr}" unless status.success?
  solution_result["tested_candidate"]["runs"]["root"].pop
  write_yaml(solution_result_path, solution_result)
  seal(solution_result_path)
  task_result["attempts"][0]["result"]["sha256"] = digest(solution_result_path)
  write_yaml(task_result_path, task_result)
  seal(task_result_path)
  evaluation["cases"].pop
  write_yaml(evaluation_path, evaluation)
  seal(evaluation_path)
  FileUtils.rm_r(negative_run_dir)

  problem["subjective_terms"] = [
    {
      "term" => "lean",
      "meaning" => "Every persisted field has a named consumer",
      "indicators" => ["consumer can be identified"],
      "counter_indicators" => ["field is retained only in case it may help later"],
      "evidence_refs" => ["case-001"],
      "status" => "confirmed"
    }
  ]
  write_yaml(problem_path, problem)
  seal(problem_path)
  task_result["problem_ref"]["sha256"] = digest(problem_path)
  write_yaml(task_result_path, task_result)
  seal(task_result_path)
  evaluation["problem_ref"]["sha256"] = digest(problem_path)
  write_yaml(evaluation_path, evaluation)
  seal(evaluation_path)
  solution["problem_ref"]["sha256"] = digest(problem_path)
  write_yaml(solution_path, solution)
  seal(solution_path)
  run["solution_ref"]["sha256"] = digest(solution_path)
  write_yaml(run_path, run)
  seal(run_path)
  solution_result["solution_ref"]["sha256"] = digest(solution_path)
  solution_result["tested_candidate"]["runs"]["root"][0]["sha256"] = digest(run_path)
  write_yaml(solution_result_path, solution_result)
  seal(solution_result_path)
  task_result["attempts"][0]["result"]["sha256"] = digest(solution_result_path)
  task_result["accepted_solution"]["solution_sha256"] = digest(solution_path)
  task_result["artifact"]["source"]["sha256"] = digest(run_path)
  write_yaml(task_result_path, task_result)
  seal(task_result_path)
  stdout, stderr, status = run_validator(validator, task)
  abort "valid optional problem content was rejected: #{stdout}#{stderr}" unless status.success?

  history_dir = task.join("problem-history/revision-001")
  history_dir.mkpath
  FileUtils.cp(problem_path, history_dir.join("skill-problem-content.yaml"))
  FileUtils.cp(problem_path.sub_ext(".sha256"), history_dir.join("skill-problem-content.sha256"))
  held_result = task.join("result.yaml.hold")
  held_result_checksum = task.join("result.sha256.hold")
  FileUtils.mv(task_result_path, held_result)
  FileUtils.mv(task_result_path.sub_ext(".sha256"), held_result_checksum)
  problem["revision"] = 2
  problem["status"] = "reopened"
  problem.delete("confirmation_ref")
  write_yaml(problem_path, problem)
  stdout, stderr, status = run_validator(validator, task)
  abort "historical solution binding was rejected during problem reopen: #{stdout}#{stderr}" unless status.success?
  evaluation_history_dir = task.join("evaluation/revisions/revision-001")
  evaluation_history_dir.mkpath
  malformed_history = Marshal.load(Marshal.dump(evaluation))
  malformed_history["revision"] = "banana"
  malformed_history["problem_ref"] = {"revision" => 999, "sha256" => "0" * 64}
  malformed_history_path = evaluation_history_dir.join("cases.yaml")
  write_yaml(malformed_history_path, malformed_history)
  seal(malformed_history_path)
  evaluation["status"] = "superseded"
  write_yaml(evaluation_path, evaluation)
  seal(evaluation_path)
  stdout, stderr, status = run_validator(validator, task)
  abort "malformed preserved evaluation suite was accepted" if status.success?
  abort "missing preserved-suite diagnostic" unless "#{stdout}#{stderr}".match?(/revision|problem_ref|ready root evaluation/i)
  evaluation["status"] = "ready"
  write_yaml(evaluation_path, evaluation)
  seal(evaluation_path)
  FileUtils.rm_r(evaluation_history_dir)
  problem["revision"] = 1
  problem["status"] = "sealed"
  problem["confirmation_ref"] = "user-turn-001"
  write_yaml(problem_path, problem)
  seal(problem_path)
  FileUtils.mv(held_result, task_result_path)
  FileUtils.mv(held_result_checksum, task_result_path.sub_ext(".sha256"))

  original_gap = problem["behavior"]["dominant_gap"]
  problem["behavior"]["dominant_gap"] = ""
  write_yaml(problem_path, problem)
  seal(problem_path)
  task_result["problem_ref"]["sha256"] = digest(problem_path)
  evaluation["problem_ref"]["sha256"] = digest(problem_path)
  solution["problem_ref"]["sha256"] = digest(problem_path)
  write_yaml(evaluation_path, evaluation)
  seal(evaluation_path)
  write_yaml(solution_path, solution)
  seal(solution_path)
  run["solution_ref"]["sha256"] = digest(solution_path)
  write_yaml(run_path, run)
  seal(run_path)
  solution_result["solution_ref"]["sha256"] = digest(solution_path)
  solution_result["tested_candidate"]["runs"]["root"][0]["sha256"] = digest(run_path)
  write_yaml(solution_result_path, solution_result)
  seal(solution_result_path)
  task_result["attempts"][0]["result"]["sha256"] = digest(solution_result_path)
  task_result["accepted_solution"]["solution_sha256"] = digest(solution_path)
  task_result["artifact"]["source"]["sha256"] = digest(run_path)
  write_yaml(task_result_path, task_result)
  seal(task_result_path)
  stdout, stderr, status = run_validator(validator, task)
  abort "reproduced failure without a dominant gap was accepted" if status.success?
  abort "missing dominant-gap diagnostic" unless "#{stdout}#{stderr}".match?(/dominant.gap/i)
  problem["behavior"]["dominant_gap"] = original_gap
  write_yaml(problem_path, problem)
  seal(problem_path)
  task_result["problem_ref"]["sha256"] = digest(problem_path)
  evaluation["problem_ref"]["sha256"] = digest(problem_path)
  solution["problem_ref"]["sha256"] = digest(problem_path)
  write_yaml(evaluation_path, evaluation)
  seal(evaluation_path)
  write_yaml(solution_path, solution)
  seal(solution_path)
  run["solution_ref"]["sha256"] = digest(solution_path)
  write_yaml(run_path, run)
  seal(run_path)
  solution_result["solution_ref"]["sha256"] = digest(solution_path)
  solution_result["tested_candidate"]["runs"]["root"][0]["sha256"] = digest(run_path)
  write_yaml(solution_result_path, solution_result)
  seal(solution_result_path)
  task_result["attempts"][0]["result"]["sha256"] = digest(solution_result_path)
  task_result["accepted_solution"]["solution_sha256"] = digest(solution_path)
  task_result["artifact"]["source"]["sha256"] = digest(run_path)
  write_yaml(task_result_path, task_result)
  seal(task_result_path)

  second_run_dir = task.join("solution-001/results/run-002")
  FileUtils.cp_r(run_dir, second_run_dir)
  second_run_path = second_run_dir.join("test-run.yaml")
  second_run = YAML.safe_load(second_run_path.read, permitted_classes: [], aliases: false)
  second_run["candidate"]["revision"] = 2
  write_yaml(second_run_path, second_run)
  seal(second_run_path)
  solution_result["tested_candidate"]["runs"]["root"] << {"path" => "results/run-002/test-run.yaml", "sha256" => digest(second_run_path)}
  write_yaml(solution_result_path, solution_result)
  seal(solution_result_path)
  task_result["attempts"][0]["result"]["sha256"] = digest(solution_result_path)
  write_yaml(task_result_path, task_result)
  seal(task_result_path)
  stdout, stderr, status = run_validator(validator, task)
  abort "accepted result mixing candidate revisions was accepted" if status.success?
  abort "missing mixed-revision diagnostic" unless "#{stdout}#{stderr}".match?(/mix candidate revisions/i)
  solution_result["tested_candidate"]["runs"]["root"].pop
  write_yaml(solution_result_path, solution_result)
  seal(solution_result_path)
  task_result["attempts"][0]["result"]["sha256"] = digest(solution_result_path)
  write_yaml(task_result_path, task_result)
  seal(task_result_path)
  FileUtils.rm_r(second_run_dir)

  task_result["accepted_solution"]["solution_id"] = "solution-999"
  write_yaml(task_result_path, task_result)
  seal(task_result_path)
  stdout, stderr, status = run_validator(validator, task)
  abort "unbound accepted solution was accepted" if status.success?
  abort "missing accepted-solution diagnostic" unless "#{stdout}#{stderr}".match?(/accepted.solution|accepted attempt/i)
  task_result["accepted_solution"]["solution_id"] = "solution-001"
  write_yaml(task_result_path, task_result)
  seal(task_result_path)

  promoted_skill.write("---\nname: altered\ndescription: Altered after acceptance.\n---\n")
  stdout, stderr, status = run_validator(validator, task)
  abort "tampered promoted Skill was accepted" if status.success?
  abort "missing promoted artifact diagnostic" unless "#{stdout}#{stderr}".match?(/artifact|digest mismatch/i)
  FileUtils.cp(candidate_skill, promoted_skill)

  run_output.write("field: changed\n")
  stdout, stderr, status = run_validator(validator, task)
  abort "tampered run output was accepted" if status.success?
  abort "missing run artifact digest diagnostic" unless "#{stdout}#{stderr}".include?("digest mismatch")
  run_output.write("field: value\n")

  composition = {
    "schema_version" => "0.2",
    "status" => "sealed",
    "components" => [
      {"id" => "coordinator", "role" => "coordinator", "source" => "generated", "skill_template" => "router-state-machine", "responsibility" => "Route work", "input_contract" => ["request"], "output_contract" => ["result"], "acceptance_contract" => ["correct route"]},
      {"id" => "worker", "role" => "worker", "source" => "generated", "skill_template" => "workflow-methodology", "responsibility" => "Do work", "input_contract" => ["request"], "output_contract" => ["result"], "acceptance_contract" => ["valid result"]}
    ],
    "edges" => [{"id" => "edge-001", "from" => "coordinator", "to" => "worker", "transfer_contract" => ["request"], "invalid_transfer_behavior" => "stop"}],
    "paths" => [{"id" => "path-001", "component_sequence" => ["coordinator", "worker"], "purpose" => "representative"}]
  }
  composition_path = task.join("solution-002/composition.yaml")
  write_yaml(composition_path, composition)
  seal(composition_path)
  composite_solution = solution.merge(
    "solution_id" => "solution-002",
    "implementation_shape" => "composite",
    "composition_sha256" => digest(composition_path)
  )
  composite_solution_path = task.join("solution-002/solution.yaml")
  write_yaml(composite_solution_path, composite_solution)
  seal(composite_solution_path)
  composition["components"][1]["source"] = "reused"
  composition["components"][1]["source_ref"] = "/definitely/missing/SKILL.md"
  composition["components"][1]["source_sha256"] = "0" * 64
  write_yaml(composition_path, composition)
  seal(composition_path)
  composite_solution["composition_sha256"] = digest(composition_path)
  write_yaml(composite_solution_path, composite_solution)
  seal(composite_solution_path)
  stdout, stderr, status = run_validator(validator, task)
  abort "missing reused component source was accepted" if status.success?
  abort "missing reused-source diagnostic" unless "#{stdout}#{stderr}".match?(/reused source.*does not exist/i)
  composition["components"][1]["source"] = "generated"
  composition["components"][1].delete("source_ref")
  composition["components"][1].delete("source_sha256")
  write_yaml(composition_path, composition)
  seal(composition_path)
  composite_solution["composition_sha256"] = digest(composition_path)
  write_yaml(composite_solution_path, composite_solution)
  seal(composite_solution_path)
  scoped_suite = {
    "schema_version" => "0.2",
    "scope" => "interface",
    "target_ref" => "worker",
    "revision" => 1,
    "status" => "ready",
    "solution_ref" => {"solution_id" => "solution-002", "sha256" => digest(composite_solution_path)},
    "composition_sha256" => digest(composition_path),
    "cases" => [{"id" => "eval-001", "kind" => "negative-trigger", "source_ref" => "fixture", "request" => "invalid transfer", "provided_artifacts" => [], "baseline_refs" => [], "observable_pass_condition" => "stop", "comparison_condition" => "preserve boundary", "protected_behavior" => []}]
  }
  scoped_path = task.join("solution-002/evaluation/interfaces/edge-001/cases.yaml")
  write_yaml(scoped_path, scoped_suite)
  seal(scoped_path)
  stdout, stderr, status = run_validator(validator, task)
  abort "invalid scoped target was accepted" if status.success?
  abort "missing scoped target diagnostic" unless "#{stdout}#{stderr}".match?(/target_ref|interface/i)

  scoped_suite["target_ref"] = "edge-001"
  scoped_suite["cases"][0]["kind"] = "representative"
  write_yaml(scoped_path, scoped_suite)
  seal(scoped_path)
  {
    "components/coordinator" => ["component", "coordinator"],
    "components/worker" => ["component", "worker"],
    "paths/path-001" => ["path", "path-001"]
  }.each do |relative_dir, (scope, target)|
    suite = Marshal.load(Marshal.dump(scoped_suite))
    suite["scope"] = scope
    suite["target_ref"] = target
    suite_path = task.join("solution-002/evaluation", relative_dir, "cases.yaml")
    write_yaml(suite_path, suite)
    seal(suite_path)
  end

  composite_run_dir = task.join("solution-002/results/run-001")
  coordinator_skill = composite_run_dir.join("candidate-snapshot/skills/coordinator/SKILL.md")
  worker_skill = composite_run_dir.join("candidate-snapshot/skills/worker/SKILL.md")
  coordinator_skill.dirname.mkpath
  worker_skill.dirname.mkpath
  coordinator_skill.write("---\nname: coordinator\ndescription: Route work.\n---\n")
  worker_skill.write("---\nname: worker\ndescription: Do work.\n---\n")
  composite_manifest = [
    {"path" => "skills/coordinator/SKILL.md", "sha256" => digest(coordinator_skill)},
    {"path" => "skills/worker/SKILL.md", "sha256" => digest(worker_skill)}
  ]
  composite_snapshot = composite_run_dir.join("evaluation-case.yaml")
  write_yaml(composite_snapshot, evaluation_case)
  composite_output = composite_run_dir.join("artifacts/output.md")
  composite_output.dirname.mkpath
  composite_output.write("composite output\n")
  composite_run = Marshal.load(Marshal.dump(run))
  composite_run["solution_ref"] = {"solution_id" => "solution-002", "sha256" => digest(composite_solution_path)}
  composite_run["candidate"] = {
    "revision" => 1,
    "snapshot_path" => "candidate-snapshot/",
    "file_manifest" => composite_manifest,
    "composition_sha256" => digest(composition_path),
    "component_revisions" => [
      {"id" => "coordinator", "revision" => 1, "snapshot_path" => "skills/coordinator/", "file_manifest" => [{"path" => "SKILL.md", "sha256" => digest(coordinator_skill)}]},
      {"id" => "worker", "revision" => 1, "snapshot_path" => "skills/worker/", "file_manifest" => [{"path" => "SKILL.md", "sha256" => digest(worker_skill)}]}
    ]
  }
  composite_run["evaluation"] = {"target_ref" => "root", "snapshot" => {"path" => "evaluation-case.yaml", "sha256" => digest(composite_snapshot)}}
  composite_run["observation"] = {"actions" => ["Ran bundle"], "summary" => "Passed root", "artifacts" => [{"kind" => "output", "path" => "artifacts/output.md", "sha256" => digest(composite_output)}]}
  composite_run_path = composite_run_dir.join("test-run.yaml")
  write_yaml(composite_run_path, composite_run)
  seal(composite_run_path)
  composite_result = {
    "schema_version" => "0.4",
    "solution_id" => "solution-002",
    "verdict" => "accepted",
    "solution_ref" => {"sha256" => digest(composite_solution_path)},
    "tested_candidate" => {"revision" => 1, "runs" => {"root" => [{"path" => "results/run-001/test-run.yaml", "sha256" => digest(composite_run_path)}]}, "file_manifest" => composite_manifest, "composition_sha256" => digest(composition_path), "component_revisions" => composite_run["candidate"]["component_revisions"]},
    "failure_class" => "none",
    "conclusion" => "Root passed without scoped evidence",
    "preserved_findings" => [],
    "lessons_for_next_solution" => [],
    "known_limits" => []
  }
  composite_result_path = task.join("solution-002/result.yaml")
  write_yaml(composite_result_path, composite_result)
  seal(composite_result_path)
  stdout, stderr, status = run_validator(validator, task)
  abort "composite result without required scoped evidence was accepted" if status.success?
  abort "missing composite scoped-evidence diagnostic" unless "#{stdout}#{stderr}".match?(/component|interface|path|scoped/i)

  scoped_targets = [
    ["component", "coordinator", task.join("solution-002/evaluation/components/coordinator/cases.yaml")],
    ["component", "worker", task.join("solution-002/evaluation/components/worker/cases.yaml")],
    ["interface", "edge-001", scoped_path],
    ["path", "path-001", task.join("solution-002/evaluation/paths/path-001/cases.yaml")]
  ]
  scoped_targets.each_with_index do |(scope, target, suite_path), index|
    local_run_dir = task.join("solution-002/results", format("run-%03d", index + 2))
    local_coordinator = local_run_dir.join("candidate-snapshot/skills/coordinator/SKILL.md")
    local_worker = local_run_dir.join("candidate-snapshot/skills/worker/SKILL.md")
    local_coordinator.dirname.mkpath
    local_worker.dirname.mkpath
    local_coordinator.write(coordinator_skill.read)
    local_worker.write(worker_skill.read)
    local_manifest = [
      {"path" => "skills/coordinator/SKILL.md", "sha256" => digest(local_coordinator)},
      {"path" => "skills/worker/SKILL.md", "sha256" => digest(local_worker)}
    ]
    local_suite = YAML.safe_load(suite_path.read, permitted_classes: [], aliases: false)
    local_snapshot = local_run_dir.join("evaluation-case.yaml")
    write_yaml(local_snapshot, local_suite["cases"].first)
    local_output = local_run_dir.join("artifacts/output.md")
    local_output.dirname.mkpath
    local_output.write("#{scope} #{target} passed\n")
    local_run = Marshal.load(Marshal.dump(composite_run))
    local_run["scope"] = scope
    local_run["candidate"]["file_manifest"] = local_manifest
    local_run["candidate"]["component_revisions"][0]["file_manifest"][0]["sha256"] = digest(local_coordinator)
    local_run["candidate"]["component_revisions"][1]["file_manifest"][0]["sha256"] = digest(local_worker)
    local_run["evaluation"] = {"target_ref" => target, "snapshot" => {"path" => "evaluation-case.yaml", "sha256" => digest(local_snapshot)}}
    local_run["observation"] = {"actions" => ["Ran #{scope}"], "summary" => "Passed #{target}", "artifacts" => [{"kind" => "output", "path" => "artifacts/output.md", "sha256" => digest(local_output)}]}
    local_run["assessment"]["comparison"] = {"baseline_refs" => [], "outcome" => "preserved", "evidence_refs" => ["artifacts/output.md"], "notes" => ""}
    local_run_path = local_run_dir.join("test-run.yaml")
    write_yaml(local_run_path, local_run)
    seal(local_run_path)
    composite_result["tested_candidate"]["runs"][scope] ||= []
    composite_result["tested_candidate"]["runs"][scope] << {"path" => "results/#{local_run_dir.basename}/test-run.yaml", "sha256" => digest(local_run_path)}
  end
  write_yaml(composite_result_path, composite_result)
  seal(composite_result_path)
  held_task_result = task.join("result.yaml.composite-hold")
  held_task_checksum = task.join("result.sha256.composite-hold")
  FileUtils.mv(task_result_path, held_task_result)
  FileUtils.mv(task_result_path.sub_ext(".sha256"), held_task_checksum)
  stdout, stderr, status = run_validator(validator, task)
  abort "valid composite evidence chain failed: #{stdout}#{stderr}" unless status.success?
  FileUtils.mv(held_task_result, task_result_path)
  FileUtils.mv(held_task_checksum, task_result_path.sub_ext(".sha256"))
  FileUtils.rm_r(task.join("solution-002"))

  problem["readiness"] = {"objective_is_concrete" => true}
  write_yaml(problem_path, problem)
  seal(problem_path)
  stdout, stderr, status = run_validator(validator, task)
  abort "derived readiness field was accepted" if status.success?
  abort "missing readiness diagnostic" unless "#{stdout}#{stderr}".include?("readiness")

  problem.delete("readiness")
  write_yaml(problem_path, problem)
  seal(problem_path)
  File.write(problem_path, File.read(problem_path).sub("Reduce noise", "Hide noise"))
  stdout, stderr, status = run_validator(validator, task)
  abort "tampered problem was accepted" if status.success?
  abort "missing checksum diagnostic" unless "#{stdout}#{stderr}".match?(/checksum|digest/i)
end

Dir.mktmpdir("creator-legacy-") do |dir|
  task = Pathname(dir).join("legacy")
  task.mkpath
  legacy = {
    "schema_version" => "0.5",
    "problem_id" => "legacy",
    "revision" => 1,
    "lifecycle" => {"status" => "sealed", "sealed_at" => "2026-01-01T00:00:00Z", "user_confirmation_ref" => "user-turn"},
    "readiness" => {"baseline_is_established" => true, "skill_need_is_resolved" => true},
    "baseline_reproduction" => {"status" => "reproduced"},
    "skill_need" => {"disposition" => "proceed-to-solution"}
  }
  path = task.join("skill-problem-content.yaml")
  write_yaml(path, legacy)
  path.sub_ext(".sha256").write("#{digest(path)}\n")
  before = digest(path)
  stdout, stderr, status = run_validator(validator, task)
  abort "supported legacy workspace failed: #{stdout}#{stderr}" unless status.success? && stdout.include?("SUPPORTED LEGACY")
  abort "legacy workspace was modified" unless before == digest(path)
end

Dir.mktmpdir("creator-no-skill-") do |dir|
  task = Pathname(dir).join("no-skill")
  task.mkpath
  request = task.join("baseline/run-001/artifacts/request.md")
  output = task.join("baseline/run-001/artifacts/output.md")
  request.dirname.mkpath
  request.write("Keep the existing behavior")
  output.write("Existing behavior is already correct")
  baseline = {
    "schema_version" => "0.2",
    "status" => "sealed",
    "source" => {"claim" => "repeatable", "user_ref" => "user-turn"},
    "case" => {"request" => "artifacts/request.md", "claimed_failure" => "No observed failure"},
    "execution" => {"mode" => "fresh-subagent", "skill_loaded" => false, "model" => "test-agent", "tools" => [], "conditions" => []},
    "observation" => {"actions" => ["Completed normally"], "summary" => "Requirement already met", "artifacts" => [{"kind" => "request", "path" => "artifacts/request.md", "sha256" => digest(request)}, {"kind" => "output", "path" => "artifacts/output.md", "sha256" => digest(output)}]},
    "outcome" => "not-reproduced",
    "notes" => ""
  }
  baseline_path = task.join("baseline/run-001/baseline-run.yaml")
  write_yaml(baseline_path, baseline)
  seal(baseline_path)
  problem = {
    "schema_version" => "0.6",
    "problem_id" => "no-skill",
    "revision" => 1,
    "status" => "sealed",
    "confirmation_ref" => "user-turn",
    "existing_skills" => [],
    "objective" => {"outcome" => "Preserve correct behavior", "value" => "Avoid needless instructions", "preferences" => []},
    "scope" => {"applies_to" => ["current task"], "includes" => ["decision"], "excludes" => []},
    "behavior" => {"baseline" => "Already correct", "desired" => "Remain correct", "dominant_gap" => ""},
    "baseline" => {"claim" => "repeatable", "status" => "not-reproduced", "runs" => [{"path" => "baseline/run-001/baseline-run.yaml", "sha256" => digest(baseline_path), "outcome" => "not-reproduced"}], "evidence_refs" => ["case-001"], "limits" => []},
    "skill_decision" => {"basis" => "normative", "disposition" => "no-skill-needed", "rationale" => "The user confirmed no independent codification value."},
    "evidence" => [{"id" => "case-001", "kind" => "success", "source_ref" => "baseline/run-001", "context" => "controlled run", "observation" => "Requirement met", "judgment" => "accepted"}],
    "constraints" => {"environment" => [], "safety" => [], "compatibility" => [], "protected_behavior" => []},
    "acceptance" => {"scenarios" => [{"id" => "scenario-001", "kind" => "representative", "context" => "same request", "expected" => "correct behavior remains"}], "criteria" => [{"id" => "criterion-001", "scenario_refs" => ["scenario-001"], "condition" => "Behavior remains correct", "method" => "inspect"}], "regression_refs" => []},
    "open_questions" => []
  }
  problem_path = task.join("skill-problem-content.yaml")
  write_yaml(problem_path, problem)
  seal(problem_path)
  result = {"schema_version" => "0.2", "outcome" => "no-skill-needed", "problem_ref" => {"revision" => 1, "sha256" => digest(problem_path)}, "reconsider_when" => ["A controlled run exhibits a material gap"]}
  result_path = task.join("result.yaml")
  write_yaml(result_path, result)
  seal(result_path)
  stdout, stderr, status = run_validator(validator, task)
  abort "valid no-Skill terminal state failed: #{stdout}#{stderr}" unless status.success?

  task.join("skill").mkpath
  stdout, stderr, status = run_validator(validator, task)
  abort "no-Skill result with promoted Skill was accepted" if status.success?
  abort "missing no-Skill artifact diagnostic" unless "#{stdout}#{stderr}".match?(/must not exist|no-skill/i)
end

Dir.mktmpdir("creator-awaiting-") do |dir|
  task = Pathname(dir).join("awaiting")
  task.mkpath
  incomplete = YAML.safe_load(root.join("skills/skill-creator-skill/assets/skill-problem-content.yaml").read, permitted_classes: [], aliases: false)
  incomplete["problem_id"] = "incomplete-awaiting"
  incomplete["status"] = "awaiting-confirmation"
  path = task.join("skill-problem-content.yaml")
  write_yaml(path, incomplete)
  stdout, stderr, status = run_validator(validator, task)
  abort "incomplete awaiting-confirmation problem was accepted" if status.success?
  abort "missing pre-confirmation readiness diagnostic" unless "#{stdout}#{stderr}".match?(/derived readiness/i)
end

puts "PASS current and legacy workspace validation"
