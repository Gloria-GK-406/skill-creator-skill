#!/usr/bin/env ruby

require "digest"
require "pathname"
require "yaml"

class WorkspaceValidator
  CURRENT_PROBLEM_VERSION = "0.6"
  LEGACY_PROBLEM_VERSIONS = %w[0.1 0.2 0.3 0.4 0.5].freeze
  PROBLEM_STATUSES = %w[draft awaiting-confirmation sealed reopened blocked].freeze
  BASELINE_STATUSES = %w[not-attempted reproduced reproducible-sample not-reproduced inconclusive blocked].freeze
  DECISIONS = %w[undecided collect-more-evidence proceed-to-solution no-skill-needed].freeze
  DECISION_BASES = %w[unclassified corrective normative].freeze
  BASELINE_CLAIMS = %w[unknown repeatable intermittent sample-only].freeze
  EVIDENCE_KINDS = %w[failure success contrast boundary].freeze
  SCENARIO_KINDS = %w[positive-trigger negative-trigger representative dominant-failure regression holdout].freeze
  EVALUATION_STATUSES = %w[draft ready superseded].freeze
  RUN_OUTCOMES = %w[not-run passed failed inconclusive].freeze
  RUN_ROUTES = %w[none candidate-implementation decomposition-required component-implementation component-contract orchestration composition-architecture solution-hypothesis problem-content evaluation environment].freeze
  SOLUTION_VERDICTS = %w[accepted rejected inconclusive superseded].freeze
  FAILURE_CLASSES = %w[none candidate-implementation component-implementation component-contract orchestration composition-architecture solution-hypothesis problem-content evaluation environment].freeze

  attr_reader :errors

  def initialize(root)
    @root = Pathname(root).expand_path
    @errors = []
  end

  def validate
    problem_path = @root.join("skill-problem-content.yaml")
    problem = read_yaml(problem_path, "problem")
    return finish(nil) unless problem

    version = problem["schema_version"].to_s
    if LEGACY_PROBLEM_VERSIONS.include?(version)
      @legacy_version = version
      validate_legacy(problem_path, problem)
      return finish(:legacy)
    end
    error("skill-problem-content.yaml: unsupported schema_version #{version.inspect}") unless version == CURRENT_PROBLEM_VERSION
    return finish(nil) unless version == CURRENT_PROBLEM_VERSION

    validate_current_problem(problem_path, problem)
    validate_baselines(problem)
    validate_evaluation(problem)
    validate_solutions(problem)
    validate_task_result(problem)
    finish(:current)
  end

  private

  def error(message)
    @errors << message
  end

  def read_yaml(path, label)
    unless path.file?
      error("#{label}: missing #{relative(path)}")
      return nil
    end
    value = YAML.safe_load(path.read, permitted_classes: [], aliases: false)
    unless value.is_a?(Hash)
      error("#{label}: expected a mapping")
      return nil
    end
    value
  rescue StandardError => e
    error("#{label}: invalid YAML: #{e.message}")
    nil
  end

  def relative(path)
    path.relative_path_from(@root).to_s
  rescue ArgumentError
    path.to_s
  end

  def digest(path)
    Digest::SHA256.file(path).hexdigest
  end

  def checksum_path_for(path)
    path.sub_ext(".sha256")
  end

  def verify_sidecar(path, required: true)
    sidecar = checksum_path_for(path)
    unless sidecar.file?
      error("#{relative(path)}: missing checksum sidecar #{sidecar.basename}") if required
      return false
    end
    line = sidecar.read.strip
    match = line.match(/\A([0-9a-f]{64})  (.+)\z/)
    unless match && match[2] == path.basename.to_s
      error("#{relative(sidecar)}: invalid checksum line")
      return false
    end
    actual = digest(path)
    if match[1] != actual
      error("#{relative(path)}: checksum mismatch (expected #{match[1]}, got #{actual})")
      return false
    end
    true
  end

  def verify_ref(base, ref, label)
    unless ref.is_a?(Hash) && nonempty?(ref["path"]) && ref["sha256"].to_s.match?(/\A[0-9a-f]{64}\z/)
      error("#{label}: expected path and sha256")
      return nil
    end
    path = base.join(ref["path"]).cleanpath
    unless inside_root?(path)
      error("#{label}: path escapes workspace: #{ref["path"]}")
      return nil
    end
    unless path.file?
      error("#{label}: missing #{relative(path)}")
      return nil
    end
    actual = digest(path)
    error("#{label}: digest mismatch for #{relative(path)}") unless actual == ref["sha256"]
    path
  end

  def verify_manifest(base, entries, label, complete: false)
    unless entries.is_a?(Array) && !entries.empty?
      error("#{label}: artifact manifest must be nonempty")
      return
    end
    unless inside_root?(base)
      error("#{label}: manifest root escapes workspace")
      return
    end
    declared = []
    entries.each_with_index do |entry, index|
      path = verify_ref(base, entry, "#{label}[#{index}]")
      if path
        relative_entry = path.relative_path_from(base.expand_path).to_s
        error("#{label}[#{index}]: path escapes manifest root") if relative_entry == ".." || relative_entry.start_with?("..#{File::SEPARATOR}")
        error("#{label}: duplicate manifest path #{relative_entry}") if declared.include?(relative_entry)
        declared << relative_entry
      end
    end
    if complete
      unless base.directory?
        error("#{label}: manifest root is not a directory")
        return
      end
      entries_on_disk = base.find.select { |path| path.file? || path.symlink? }
      symlinks = entries_on_disk.select(&:symlink?).map { |path| path.relative_path_from(base).to_s }
      error("#{label}: symbolic links are not allowed: #{symlinks.join(", ")}") unless symlinks.empty?
      actual = entries_on_disk.reject(&:symlink?).map { |path| path.relative_path_from(base).to_s }.sort
      missing = actual - declared
      extra = declared - actual
      error("#{label}: undeclared files: #{missing.join(", ")}") unless missing.empty?
      error("#{label}: manifest declares missing files: #{extra.join(", ")}") unless extra.empty?
    end
  end

  def inside_root?(path)
    expanded = path.expand_path
    expanded == @root || expanded.to_s.start_with?("#{@root}#{File::SEPARATOR}")
  end

  def nonempty?(value)
    value.is_a?(String) ? !value.strip.empty? : !value.nil?
  end

  def validate_allowed_keys(object, allowed, label)
    return unless object.is_a?(Hash)
    (object.keys.map(&:to_s) - allowed).sort.each { |key| error("#{label}: unsupported field #{key}") }
  end

  def require_nonempty_list(object, key, label)
    value = object[key]
    error("#{label}.#{key}: expected nonempty list") unless value.is_a?(Array) && !value.empty?
  end

  def current_problem_ref?(ref, problem)
    ref.is_a?(Hash) && ref["revision"] == problem["revision"] && ref["sha256"] == digest(@root.join("skill-problem-content.yaml"))
  end

  def known_problem_ref?(ref, problem)
    return true if current_problem_ref?(ref, problem)
    return false unless ref.is_a?(Hash) && ref["revision"].is_a?(Integer) && ref["revision"] > 0 && ref["sha256"].to_s.match?(/\A[0-9a-f]{64}\z/)
    path = @root.join("problem-history", format("revision-%03d", ref["revision"]), "skill-problem-content.yaml")
    return false unless path.file? && digest(path) == ref["sha256"]
    historical = read_yaml(path, "historical problem")
    return false unless historical && historical["revision"] == ref["revision"]
    verify_sidecar(path)
    true
  end

  def validate_legacy(path, problem)
    verify_legacy_sidecar(path, required: problem.dig("lifecycle", "status") == "sealed")
    error("legacy problem: missing lifecycle.status") unless nonempty?(problem.dig("lifecycle", "status"))
  end

  def verify_legacy_sidecar(path, required: true)
    sidecar = checksum_path_for(path)
    unless sidecar.file?
      error("#{relative(path)}: missing checksum sidecar #{sidecar.basename}") if required
      return false
    end
    line = sidecar.read.strip
    match = line.match(/\A([0-9a-f]{64})(?:  (.+))?\z/)
    unless match && (!match[2] || match[2] == path.basename.to_s)
      error("#{relative(sidecar)}: invalid legacy checksum line")
      return false
    end
    actual = digest(path)
    if match[1] != actual
      error("#{relative(path)}: checksum mismatch (expected #{match[1]}, got #{actual})")
      return false
    end
    true
  end

  def validate_current_problem(path, problem)
    validate_allowed_keys(problem, %w[schema_version problem_id revision status confirmation_ref existing_skills objective scope behavior baseline skill_decision evidence subjective_terms user_diagnoses problem_hypotheses constraints acceptance open_questions], "problem")
    forbidden = %w[last_updated lifecycle readiness solution_exclusions]
    forbidden.each { |key| error("problem: unsupported derived or constant field #{key}") if problem.key?(key) }

    required = %w[problem_id revision status existing_skills objective scope behavior baseline skill_decision evidence constraints acceptance open_questions]
    required.each { |key| error("problem: missing #{key}") unless problem.key?(key) }
    error("problem.status: invalid #{problem["status"].inspect}") unless PROBLEM_STATUSES.include?(problem["status"])
    error("problem.revision: expected positive integer") unless problem["revision"].is_a?(Integer) && problem["revision"] > 0
    unless problem["existing_skills"].is_a?(Array) && problem["existing_skills"].all? { |path_value| nonempty?(path_value) }
      error("problem.existing_skills: expected a list of nonempty Skill root paths")
    end

    if problem["status"] == "sealed"
      error("problem.confirmation_ref: required when sealed") unless nonempty?(problem["confirmation_ref"])
      verify_sidecar(path)
    elsif problem.key?("confirmation_ref") && nonempty?(problem["confirmation_ref"])
      error("problem.confirmation_ref: allowed only for a sealed revision")
    end

    objective = problem.fetch("objective", {})
    validate_allowed_keys(objective, %w[outcome value preferences], "problem.objective")
    %w[outcome value].each { |key| error("problem.objective.#{key}: required") unless nonempty?(objective[key]) }
    error("problem.objective.preferences: expected list") unless objective["preferences"].is_a?(Array)

    scope = problem.fetch("scope", {})
    validate_allowed_keys(scope, %w[applies_to includes excludes], "problem.scope")
    %w[applies_to includes excludes].each { |key| error("problem.scope.#{key}: expected list") unless scope[key].is_a?(Array) }

    behavior = problem.fetch("behavior", {})
    validate_allowed_keys(behavior, %w[baseline desired dominant_gap], "problem.behavior")
    %w[baseline desired].each { |key| error("problem.behavior.#{key}: required") unless nonempty?(behavior[key]) }
    error("problem.behavior.dominant_gap: required (use an empty string only for normative work)") unless behavior.key?("dominant_gap")

    baseline = problem.fetch("baseline", {})
    validate_allowed_keys(baseline, %w[claim status runs evidence_refs limits], "problem.baseline")
    error("problem.baseline.claim: invalid") unless BASELINE_CLAIMS.include?(baseline["claim"])
    error("problem.baseline.status: invalid") unless BASELINE_STATUSES.include?(baseline["status"])
    error("problem.baseline.runs: expected list") unless baseline["runs"].is_a?(Array)
    %w[evidence_refs limits].each { |key| error("problem.baseline.#{key}: expected list") unless baseline[key].is_a?(Array) }

    decision = problem.fetch("skill_decision", {})
    validate_allowed_keys(decision, %w[basis disposition rationale], "problem.skill_decision")
    error("problem.skill_decision.basis: invalid") unless DECISION_BASES.include?(decision["basis"])
    error("problem.skill_decision.disposition: invalid") unless DECISIONS.include?(decision["disposition"])
    if problem["status"] == "sealed"
      unless %w[proceed-to-solution no-skill-needed].include?(decision["disposition"])
        error("problem.skill_decision.disposition: unresolved sealed problem")
      end
      error("problem.skill_decision.rationale: required when sealed") unless nonempty?(decision["rationale"])
    end

    constraints = problem.fetch("constraints", {})
    validate_allowed_keys(constraints, %w[environment safety compatibility protected_behavior], "problem.constraints")
    %w[environment safety compatibility protected_behavior].each do |key|
      error("problem.constraints.#{key}: expected list") unless constraints[key].is_a?(Array)
    end

    acceptance = problem.fetch("acceptance", {})
    validate_allowed_keys(acceptance, %w[scenarios criteria regression_refs], "problem.acceptance")
    error("problem.acceptance.regression_refs: expected list") unless acceptance["regression_refs"].is_a?(Array)

    validate_optional_problem_content(problem)

    validate_problem_references(problem)
    if %w[awaiting-confirmation sealed].include?(problem["status"])
      derive_readiness(problem).each { |item| error("derived readiness: #{item}") }
    end
  end

  def derive_readiness(problem)
    failures = []
    failures << "scope.applies_to is empty" unless problem.dig("scope", "applies_to").is_a?(Array) && !problem.dig("scope", "applies_to").empty?
    failures << "scope.includes is empty" unless problem.dig("scope", "includes").is_a?(Array) && !problem.dig("scope", "includes").empty?
    failures << "baseline is not established" unless %w[reproduced reproducible-sample not-reproduced].include?(problem.dig("baseline", "status"))
    failures << "baseline has no digest-bound run" unless problem.dig("baseline", "runs").is_a?(Array) && !problem.dig("baseline", "runs").empty?
    failures << "evidence is empty" unless problem["evidence"].is_a?(Array) && !problem["evidence"].empty?
    failures << "acceptance scenarios are empty" unless problem.dig("acceptance", "scenarios").is_a?(Array) && !problem.dig("acceptance", "scenarios").empty?
    failures << "acceptance criteria are empty" unless problem.dig("acceptance", "criteria").is_a?(Array) && !problem.dig("acceptance", "criteria").empty?
    if (problem.dig("baseline", "status") == "reproduced" || Array(problem["evidence"]).any? { |item| item.is_a?(Hash) && item["kind"] == "failure" }) && !nonempty?(problem.dig("behavior", "dominant_gap"))
      failures << "behavior.dominant_gap is empty despite observed failure evidence"
    end
    open = Array(problem["open_questions"]).select { |question| question.is_a?(Hash) && question["status"] == "open" }
    failures << "open questions remain: #{open.map { |question| question["id"] }.join(", ")}" unless open.empty?
    if problem.dig("skill_decision", "basis") == "corrective" && !Array(problem["evidence"]).any? { |item| item.is_a?(Hash) && item["kind"] == "failure" }
      failures << "corrective decision has no failure evidence"
    end
    if problem.dig("skill_decision", "basis") == "corrective" && problem.dig("skill_decision", "disposition") == "proceed-to-solution" && !%w[reproduced reproducible-sample].include?(problem.dig("baseline", "status"))
      failures << "corrective creation lacks a reproduced failure or reproducible sample"
    end
    if problem.dig("skill_decision", "basis") == "normative" && !nonempty?(problem.dig("objective", "value"))
      failures << "normative decision has no confirmed standalone value"
    end
    failures
  end

  def validate_optional_problem_content(problem)
    Array(problem["subjective_terms"]).each_with_index do |item, index|
      label = "problem.subjective_terms[#{index}]"
      unless item.is_a?(Hash)
        error("#{label}: expected mapping")
        next
      end
      validate_allowed_keys(item, %w[term meaning indicators counter_indicators evidence_refs status], label)
      %w[term meaning status].each { |key| error("#{label}.#{key}: required") unless nonempty?(item[key]) }
      %w[indicators counter_indicators evidence_refs].each { |key| error("#{label}.#{key}: expected list") unless item[key].is_a?(Array) }
    end
    %w[user_diagnoses problem_hypotheses].each do |collection|
      next unless problem.key?(collection)
      error("problem.#{collection}: expected list") unless problem[collection].is_a?(Array)
    end
  end

  def validate_problem_references(problem)
    evidence_ids = unique_ids(problem["evidence"], "problem.evidence")
    scenarios = problem.dig("acceptance", "scenarios")
    scenario_ids = unique_ids(scenarios, "problem.acceptance.scenarios")
    question_ids = unique_ids(problem["open_questions"], "problem.open_questions")

    Array(scenarios).each do |scenario|
      next unless scenario.is_a?(Hash)
      validate_allowed_keys(scenario, %w[id kind context expected origin_question_refs], "scenario #{scenario["id"]}")
      error("scenario #{scenario["id"]}: invalid kind") unless SCENARIO_KINDS.include?(scenario["kind"])
      %w[context expected].each { |key| error("scenario #{scenario["id"]}: missing #{key}") unless nonempty?(scenario[key]) }
      Array(scenario["origin_question_refs"]).each do |ref|
        error("scenario #{scenario["id"]}: dangling question ref #{ref}") unless question_ids.include?(ref)
      end
    end

    criterion_ids = unique_ids(problem.dig("acceptance", "criteria"), "problem.acceptance.criteria")
    Array(problem.dig("acceptance", "criteria")).each do |criterion|
      next unless criterion.is_a?(Hash)
      validate_allowed_keys(criterion, %w[id scenario_refs condition method], "criterion #{criterion["id"]}")
      require_nonempty_list(criterion, "scenario_refs", "criterion #{criterion["id"]}")
      %w[condition method].each { |key| error("criterion #{criterion["id"]}: missing #{key}") unless nonempty?(criterion[key]) }
      Array(criterion["scenario_refs"]).each do |ref|
        error("criterion #{criterion["id"]}: dangling scenario ref #{ref}") unless scenario_ids.include?(ref) || evidence_ids.include?(ref)
      end
    end
    Array(problem.dig("acceptance", "regression_refs")).each do |ref|
      error("acceptance.regression_refs: dangling ref #{ref}") unless scenario_ids.include?(ref) || evidence_ids.include?(ref)
    end
    Array(problem["evidence"]).each do |item|
      next unless item.is_a?(Hash)
      validate_allowed_keys(item, %w[id kind source_ref context observation judgment desired_difference], "evidence #{item["id"]}")
      error("evidence #{item["id"]}: invalid kind") unless EVIDENCE_KINDS.include?(item["kind"])
      %w[source_ref context observation judgment].each { |key| error("evidence #{item["id"]}: missing #{key}") unless nonempty?(item[key]) }
    end
    Array(problem["subjective_terms"]).each_with_index do |item, index|
      next unless item.is_a?(Hash)
      Array(item["evidence_refs"]).each do |ref|
        error("problem.subjective_terms[#{index}]: dangling evidence ref #{ref}") unless evidence_ids.include?(ref)
      end
    end
    Array(problem.dig("baseline", "evidence_refs")).each do |ref|
      error("problem.baseline.evidence_refs: dangling ref #{ref}") unless evidence_ids.include?(ref)
    end
    Array(problem["open_questions"]).each do |question|
      next unless question.is_a?(Hash)
      validate_allowed_keys(question, %w[id question why_it_matters status accepted_bound], "question #{question["id"]}")
      error("question #{question["id"]}: invalid status") unless %w[open bounded].include?(question["status"])
      %w[question why_it_matters].each { |key| error("question #{question["id"]}: missing #{key}") unless nonempty?(question[key]) }
      if question["status"] == "bounded"
        error("question #{question["id"]}: bounded question needs accepted_bound") unless nonempty?(question["accepted_bound"])
      elsif question.key?("accepted_bound")
        error("question #{question["id"]}: accepted_bound is only valid when bounded")
      end
    end
    criterion_ids
  end

  def unique_ids(items, label)
    ids = []
    unless items.is_a?(Array)
      error("#{label}: expected list")
      return ids
    end
    items.each_with_index do |item, index|
      unless item.is_a?(Hash) && nonempty?(item["id"])
        error("#{label}[#{index}]: missing id")
        next
      end
      error("#{label}: duplicate id #{item["id"]}") if ids.include?(item["id"])
      ids << item["id"]
    end
    ids
  end

  def validate_baselines(problem)
    Array(problem.dig("baseline", "runs")).each_with_index do |ref, index|
      path = verify_ref(@root, ref, "problem.baseline.runs[#{index}]")
      next unless path
      baseline = read_yaml(path, "baseline run")
      next unless baseline
      if baseline["schema_version"] == "0.2"
        validate_allowed_keys(baseline, %w[schema_version status source case execution observation outcome notes], relative(path))
        error("#{relative(path)}: invalid status #{baseline["status"].inspect}") unless %w[draft sealed].include?(baseline["status"])
        error("#{relative(path)}: accepted baseline must be sealed") unless baseline["status"] == "sealed"
        expected_skill_loaded = !Array(problem["existing_skills"]).empty?
        unless baseline.dig("execution", "skill_loaded") == expected_skill_loaded
          mode = expected_skill_loaded ? "existing-Skill modification" : "new-Skill creation"
          error("#{relative(path)}: skill_loaded must be #{expected_skill_loaded} for #{mode}")
        end
        error("#{relative(path)}: baseline outcome does not match problem ref") unless baseline["outcome"] == ref["outcome"]
        error("#{relative(path)}: invalid baseline outcome") unless %w[reproduced reproducible-sample not-reproduced inconclusive blocked].include?(baseline["outcome"])
        error("#{relative(path)}: invalid source claim") unless BASELINE_CLAIMS.include?(baseline.dig("source", "claim"))
        error("#{relative(path)}: invalid execution mode") unless %w[fresh-subagent independent-session supplied-sample].include?(baseline.dig("execution", "mode"))
        error("#{relative(path)}: missing claimed failure") unless nonempty?(baseline.dig("case", "claimed_failure"))
        verify_sidecar(path)
        verify_manifest(path.dirname, baseline.dig("observation", "artifacts"), "#{relative(path)} artifacts")
      elsif baseline["schema_version"] == "0.1"
        verify_sidecar(path)
      else
        error("#{relative(path)}: unsupported baseline schema_version #{baseline["schema_version"].inspect}")
      end
    end
  end

  def validate_evaluation(problem)
    path = @root.join("evaluation/cases.yaml")
    return unless path.file?
    evaluation = read_yaml(path, "evaluation")
    return unless evaluation
    unless evaluation["schema_version"] == "0.3"
      error("evaluation: unsupported schema_version #{evaluation["schema_version"].inspect}")
      return
    end
    validate_allowed_keys(evaluation, %w[schema_version revision status problem_ref cases], "evaluation")
    error("evaluation.status: invalid #{evaluation["status"].inspect}") unless EVALUATION_STATUSES.include?(evaluation["status"])
    error("evaluation.revision: expected positive integer") unless evaluation["revision"].is_a?(Integer) && evaluation["revision"] > 0
    verify_sidecar(path, required: evaluation["status"] == "ready")
    evaluation_ref = evaluation["problem_ref"]
    error("evaluation.problem_ref does not bind a known problem revision") unless known_problem_ref?(evaluation_ref, problem)
    if problem["status"] == "sealed" && !current_problem_ref?(evaluation_ref, problem)
      error("evaluation.problem_ref must bind the current sealed problem revision")
    end
    unique_ids(evaluation["cases"], "evaluation.cases")
    Array(evaluation["cases"]).each do |item|
      next unless item.is_a?(Hash)
      validate_allowed_keys(item, %w[id kind source_ref request provided_artifacts baseline_refs observable_pass_condition comparison_condition protected_behavior evaluator_context], "evaluation case #{item["id"]}")
      error("evaluation case #{item["id"]}: invalid kind") unless SCENARIO_KINDS.include?(item["kind"])
      %w[source_ref request].each { |key| error("evaluation case #{item["id"]}: missing #{key}") unless nonempty?(item[key]) }
      error("evaluation case #{item["id"]}: missing pass condition") unless nonempty?(item["observable_pass_condition"])
      error("evaluation case #{item["id"]}: missing comparison condition") unless nonempty?(item["comparison_condition"])
      verify_manifest(@root, item["provided_artifacts"], "evaluation case #{item["id"]} provided_artifacts") unless Array(item["provided_artifacts"]).empty?
      Array(item["baseline_refs"]).each_with_index { |ref, index| verify_ref(@root, ref, "evaluation case #{item["id"]} baseline_refs[#{index}]") }
    end
  end

  def validate_solutions(problem)
    @root.children.select { |path| path.directory? && path.basename.to_s.match?(/\Asolution-\d{3}\z/) }.sort.each do |dir|
      validate_solution(dir, problem)
    end
  end

  def validate_solution(dir, problem)
    path = dir.join("solution.yaml")
    solution = read_yaml(path, "solution")
    return unless solution
    if solution["schema_version"] == "0.3"
      verify_sidecar(path, required: solution["status"] == "sealed")
      return
    end
    unless solution["schema_version"] == "0.4"
      error("#{relative(path)}: unsupported schema_version #{solution["schema_version"].inspect}")
      return
    end
    validate_allowed_keys(solution, %w[schema_version solution_id status problem_ref core_problem_hypothesis solution_hypothesis lifecycle_action implementation_shape skill_template composition_sha256], relative(path))
    error("#{relative(path)}: invalid status #{solution["status"].inspect}") unless %w[draft sealed].include?(solution["status"])
    verify_sidecar(path, required: solution["status"] == "sealed")
    if solution["status"] != "sealed" && (dir.join("results").directory? || dir.join("result.yaml").file?)
      error("#{relative(path)}: solution with runs or a result must be sealed")
    end
    error("#{relative(path)}: solution_id does not match directory") unless solution["solution_id"] == dir.basename.to_s
    %w[core_problem_hypothesis solution_hypothesis lifecycle_action skill_template].each do |key|
      error("#{relative(path)}: missing #{key}") unless nonempty?(solution[key])
    end
    action = solution["lifecycle_action"]
    error("#{relative(path)}: invalid lifecycle_action") unless %w[create patch rewrite split merge].include?(action)
    existing_count = Array(problem["existing_skills"]).length
    if existing_count.zero?
      error("#{relative(path)}: creation requires lifecycle_action create") unless action == "create"
    else
      error("#{relative(path)}: existing Skills require a modification lifecycle_action") if action == "create"
      error("#{relative(path)}: merge requires at least two existing Skills") if action == "merge" && existing_count < 2
    end
    error("#{relative(path)}: problem_ref does not bind a known problem revision") unless known_problem_ref?(solution["problem_ref"], problem)
    shape = solution["implementation_shape"]
    error("#{relative(path)}: invalid implementation_shape") unless %w[single composite].include?(shape)
    if shape == "single"
      error("#{relative(path)}: single solution contains composition_sha256") if solution.key?("composition_sha256")
    elsif shape == "composite"
      validate_composition(dir, solution)
    end
    validate_solution_runs(dir, solution)
    validate_solution_result(dir, solution)
  end

  def validate_composition(dir, solution)
    path = dir.join("composition.yaml")
    composition = read_yaml(path, "composition")
    return unless composition
    unless composition["schema_version"] == "0.2"
      error("#{relative(path)}: unsupported schema_version #{composition["schema_version"].inspect}")
      return
    end
    validate_allowed_keys(composition, %w[schema_version status components edges paths], relative(path))
    error("#{relative(path)}: invalid status #{composition["status"].inspect}") unless %w[draft sealed].include?(composition["status"])
    verify_sidecar(path, required: composition["status"] == "sealed")
    if solution["status"] == "sealed" && composition["status"] != "sealed"
      error("#{relative(path)}: sealed composite solution requires a sealed composition")
    end
    error("#{relative(path)}: solution composition digest mismatch") unless solution["composition_sha256"] == digest(path)
    components = Array(composition["components"])
    error("#{relative(path)}: composite needs a coordinator and at least one additional component") unless components.length >= 2
    ids = unique_ids(components, "#{relative(path)} components")
    coordinators = components.count { |component| component.is_a?(Hash) && component["role"] == "coordinator" }
    error("#{relative(path)}: expected exactly one coordinator, found #{coordinators}") unless coordinators == 1
    components.each do |component|
      next unless component.is_a?(Hash)
      validate_allowed_keys(component, %w[id role source source_ref source_sha256 skill_template responsibility input_contract output_contract acceptance_contract], "#{relative(path)} component #{component["id"]}")
      error("#{relative(path)} component #{component["id"]}: invalid role") unless %w[coordinator worker shared-rules].include?(component["role"])
      if component["source"] == "reused"
        unless nonempty?(component["source_ref"]) && component["source_sha256"].to_s.match?(/\A[0-9a-f]{64}\z/)
          error("#{relative(path)} component #{component["id"]}: reused content is not pinned")
        else
          verify_reused_source(component, path, dir)
        end
      elsif component["source"] == "generated"
        error("#{relative(path)} component #{component["id"]}: generated content has reused-only fields") if component.key?("source_ref") || component.key?("source_sha256")
      else
        error("#{relative(path)} component #{component["id"]}: invalid source")
      end
      %w[responsibility input_contract output_contract acceptance_contract].each do |key|
        error("#{relative(path)} component #{component["id"]}: missing #{key}") unless component.key?(key)
      end
      %w[input_contract output_contract acceptance_contract].each do |key|
        require_nonempty_list(component, key, "#{relative(path)} component #{component["id"]}")
      end
      error("#{relative(path)} component #{component["id"]}: missing responsibility") unless nonempty?(component["responsibility"])
      error("#{relative(path)} component #{component["id"]}: missing skill_template") unless nonempty?(component["skill_template"])
    end
    edges = Array(composition["edges"])
    edge_ids = unique_ids(edges, "#{relative(path)} edges")
    edges.each do |edge|
      next unless edge.is_a?(Hash)
      validate_allowed_keys(edge, %w[id from to transfer_contract invalid_transfer_behavior], "#{relative(path)} edge #{edge["id"]}")
      %w[from to].each { |key| error("#{relative(path)} edge #{edge["id"]}: dangling #{key}") unless ids.include?(edge[key]) }
      require_nonempty_list(edge, "transfer_contract", "#{relative(path)} edge #{edge["id"]}")
      error("#{relative(path)} edge #{edge["id"]}: missing invalid_transfer_behavior") unless nonempty?(edge["invalid_transfer_behavior"])
    end
    validate_acyclic(ids, edges, path)
    unique_ids(composition["paths"], "#{relative(path)} paths")
    error("#{relative(path)}: paths must be nonempty") if Array(composition["paths"]).empty?
    Array(composition["paths"]).each do |route|
      next unless route.is_a?(Hash)
      validate_allowed_keys(route, %w[id component_sequence purpose], "#{relative(path)} path #{route["id"]}")
      sequence = Array(route["component_sequence"])
      error("#{relative(path)} path #{route["id"]}: component_sequence must include at least two components") unless sequence.length >= 2
      error("#{relative(path)} path #{route["id"]}: missing purpose") unless nonempty?(route["purpose"])
      sequence.each { |id| error("#{relative(path)} path #{route["id"]}: unknown component #{id}") unless ids.include?(id) }
      sequence.each_cons(2) do |from, to|
        error("#{relative(path)} path #{route["id"]}: missing edge #{from} -> #{to}") unless edges.any? { |edge| edge["from"] == from && edge["to"] == to }
      end
    end
    validate_scoped_evaluations(dir, solution, composition, ids, edge_ids)
    edge_ids
  end

  def verify_reused_source(component, composition_path, solution_dir)
    ref = Pathname(component["source_ref"])
    source = ref.absolute? ? ref.cleanpath : @root.join(ref).cleanpath
    unless source.exist?
      error("#{relative(composition_path)} component #{component["id"]}: reused source does not exist: #{component["source_ref"]}")
      return
    end
    if source.symlink?
      error("#{relative(composition_path)} component #{component["id"]}: reused source must not be a symbolic link")
      return
    end
    actual = if source.file?
      Digest::SHA256.file(source).hexdigest
    elsif source.directory?
      reusable_directory_digest(source, composition_path, component["id"])
    end
    error("#{relative(composition_path)} component #{component["id"]}: reused source digest mismatch") if actual && actual != component["source_sha256"]
  end

  def reusable_directory_digest(source, composition_path, component_id)
    entries = source.find.select { |path| path.file? || path.symlink? }
    symlinks = entries.select(&:symlink?)
    unless symlinks.empty?
      error("#{relative(composition_path)} component #{component_id}: reused source contains symbolic links")
      return nil
    end
    manifest = entries.sort_by(&:to_s).map do |path|
      relative_source = path.relative_path_from(source).to_s
      "#{Digest::SHA256.file(path).hexdigest}  #{relative_source}\n"
    end.join
    Digest::SHA256.hexdigest(manifest)
  end

  def validate_scoped_evaluations(dir, solution, composition, component_ids, edge_ids)
    path_ids = Array(composition["paths"]).each_with_object([]) do |item, ids|
      ids << item["id"] if item.is_a?(Hash) && item["id"]
    end
    scopes = {
      "components" => ["component", component_ids],
      "interfaces" => ["interface", edge_ids],
      "paths" => ["path", path_ids]
    }
    scopes.each do |folder, (expected_scope, valid_targets)|
      base = dir.join("evaluation", folder)
      next unless base.directory?
      base.children.select(&:directory?).sort.each do |target_dir|
        path = target_dir.join("cases.yaml")
        suite = read_yaml(path, "scoped evaluation")
        next unless suite
        unless suite["schema_version"] == "0.2"
          error("#{relative(path)}: unsupported schema_version #{suite["schema_version"].inspect}")
          next
        end
        validate_allowed_keys(suite, %w[schema_version scope target_ref revision status solution_ref composition_sha256 cases], relative(path))
        error("#{relative(path)}: invalid status #{suite["status"].inspect}") unless EVALUATION_STATUSES.include?(suite["status"])
        error("#{relative(path)}: revision must be a positive integer") unless suite["revision"].is_a?(Integer) && suite["revision"] > 0
        verify_sidecar(path, required: suite["status"] == "ready")
        target = suite["target_ref"]
        error("#{relative(path)}: scope must be #{expected_scope}") unless suite["scope"] == expected_scope
        error("#{relative(path)}: target_ref must match directory #{target_dir.basename}") unless target == target_dir.basename.to_s
        error("#{relative(path)}: unknown #{expected_scope} target_ref #{target.inspect}") unless valid_targets.include?(target)
        unless suite.dig("solution_ref", "solution_id") == solution["solution_id"] && suite.dig("solution_ref", "sha256") == digest(dir.join("solution.yaml"))
          error("#{relative(path)}: solution_ref mismatch")
        end
        error("#{relative(path)}: composition digest mismatch") unless suite["composition_sha256"] == digest(dir.join("composition.yaml"))
        unique_ids(suite["cases"], "#{relative(path)} cases")
        Array(suite["cases"]).each do |item|
          next unless item.is_a?(Hash)
          validate_allowed_keys(item, %w[id kind source_ref request provided_artifacts baseline_refs observable_pass_condition comparison_condition protected_behavior evaluator_context], "#{relative(path)} case #{item["id"]}")
          error("#{relative(path)} case #{item["id"]}: invalid kind") unless SCENARIO_KINDS.include?(item["kind"])
          %w[source_ref request].each { |key| error("#{relative(path)} case #{item["id"]}: missing #{key}") unless nonempty?(item[key]) }
          error("#{relative(path)} case #{item["id"]}: missing pass condition") unless nonempty?(item["observable_pass_condition"])
          error("#{relative(path)} case #{item["id"]}: missing comparison condition") unless nonempty?(item["comparison_condition"])
          verify_manifest(@root, item["provided_artifacts"], "#{relative(path)} case #{item["id"]} provided_artifacts") unless Array(item["provided_artifacts"]).empty?
          Array(item["baseline_refs"]).each_with_index { |ref, index| verify_ref(@root, ref, "#{relative(path)} case #{item["id"]} baseline_refs[#{index}]") }
        end
      end
    end
  end

  def validate_acyclic(ids, edges, path)
    incoming = ids.each_with_object({}) { |id, memo| memo[id] = 0 }
    adjacency = ids.each_with_object({}) { |id, memo| memo[id] = [] }
    edges.each do |edge|
      next unless incoming.key?(edge["from"]) && incoming.key?(edge["to"])
      adjacency[edge["from"]] << edge["to"]
      incoming[edge["to"]] += 1
    end
    queue = incoming.select { |_id, count| count.zero? }.keys
    seen = 0
    until queue.empty?
      id = queue.shift
      seen += 1
      adjacency[id].each do |target|
        incoming[target] -= 1
        queue << target if incoming[target].zero?
      end
    end
    error("#{relative(path)}: component graph contains a cycle") unless seen == ids.length
  end

  def validate_solution_runs(dir, solution)
    results = dir.join("results")
    return unless results.directory?
    results.children.select(&:directory?).sort.each do |run_dir|
      path = run_dir.join("test-run.yaml")
      next unless path.file?
      run = read_yaml(path, "test run")
      next unless run
      if run["schema_version"] == "0.3"
        next
      elsif run["schema_version"] != "0.4"
        error("#{relative(path)}: unsupported schema_version #{run["schema_version"].inspect}")
        next
      end
      validate_current_run(path, run, dir, solution)
    end
  end

  def validate_current_run(path, run, solution_dir, solution)
    validate_allowed_keys(run, %w[schema_version status scope solution_ref candidate evaluation environment observation assessment verdict], relative(path))
    run_shapes = {
      "solution_ref" => %w[solution_id sha256],
      "candidate" => %w[revision snapshot_path file_manifest composition_sha256 component_revisions],
      "evaluation" => %w[target_ref snapshot],
      "environment" => %w[model tools conditions],
      "observation" => %w[actions summary artifacts],
      "assessment" => %w[skill_execution acceptance comparison],
      "verdict" => %w[outcome route evidence_refs notes]
    }
    malformed_run = false
    run_shapes.each do |name, allowed|
      section = run[name]
      unless section.is_a?(Hash)
        error("#{relative(path)} #{name}: expected mapping")
        malformed_run = true
        next
      end
      validate_allowed_keys(section, allowed, "#{relative(path)} #{name}")
    end
    return if malformed_run
    unless run.dig("evaluation", "snapshot").is_a?(Hash)
      error("#{relative(path)} evaluation.snapshot: expected mapping")
      return
    end
    validate_allowed_keys(run.dig("evaluation", "snapshot"), %w[path sha256], "#{relative(path)} evaluation.snapshot")
    Array(run.dig("candidate", "file_manifest")).each_with_index do |entry, index|
      validate_allowed_keys(entry, %w[path sha256], "#{relative(path)} candidate.file_manifest[#{index}]")
    end
    Array(run.dig("observation", "artifacts")).each_with_index do |entry, index|
      validate_allowed_keys(entry, %w[kind path sha256], "#{relative(path)} observation.artifacts[#{index}]")
    end
    error("#{relative(path)}: invalid status #{run["status"].inspect}") unless %w[draft sealed].include?(run["status"])
    verify_sidecar(path, required: run["status"] == "sealed")
    error("#{relative(path)}: solution_ref mismatch") unless run.dig("solution_ref", "solution_id") == solution["solution_id"] && run.dig("solution_ref", "sha256") == digest(solution_dir.join("solution.yaml"))
    error("#{relative(path)}: invalid scope") unless %w[root component interface path].include?(run["scope"])
    if run["scope"] == "root"
      error("#{relative(path)}: root run target_ref must be root") unless run.dig("evaluation", "target_ref") == "root"
    elsif run.dig("evaluation", "target_ref") == "root"
      error("#{relative(path)}: scoped run must identify a non-root target")
    end
    error("#{relative(path)}: candidate revision must be a positive integer") unless run.dig("candidate", "revision").is_a?(Integer) && run.dig("candidate", "revision") > 0
    verify_manifest(path.dirname.join(run.dig("candidate", "snapshot_path").to_s), run.dig("candidate", "file_manifest"), "#{relative(path)} candidate manifest", complete: true)
    evaluation_kind = nil
    snapshot = verify_ref(path.dirname, run.dig("evaluation", "snapshot"), "#{relative(path)} evaluation snapshot")
    if snapshot
      evaluation_case = read_yaml(snapshot, "evaluation snapshot")
      evaluation_kind = evaluation_case["kind"] if evaluation_case
      if evaluation_case && !evaluation_case_declared?(evaluation_case, run, solution_dir, solution)
        error("#{relative(path)}: evaluation snapshot is not an exact case from a sealed suite for this target")
      end
    end
    verify_manifest(path.dirname, run.dig("observation", "artifacts"), "#{relative(path)} observation artifacts")
    assessment = run["assessment"]
    unless assessment.is_a?(Hash)
      error("#{relative(path)} assessment: expected mapping")
      return
    end
    assessment_shapes = {
      "skill_execution" => %w[activated followed evidence_refs],
      "acceptance" => %w[outcome evidence_refs notes],
      "comparison" => %w[baseline_refs outcome evidence_refs notes]
    }
    malformed_assessment = false
    assessment_shapes.each do |name, allowed|
      section = assessment[name]
      unless section.is_a?(Hash)
        error("#{relative(path)} assessment.#{name}: expected mapping")
        malformed_assessment = true
        next
      end
      validate_allowed_keys(section, allowed, "#{relative(path)} assessment.#{name}")
    end
    return if malformed_assessment
    Array(assessment.dig("comparison", "baseline_refs")).each_with_index do |ref, index|
      verify_ref(@root, ref, "#{relative(path)} comparison baseline_refs[#{index}]")
    end
    validate_run_evidence_refs(path, run)
    verdict = run.fetch("verdict", {})
    error("#{relative(path)}: invalid verdict outcome #{verdict["outcome"].inspect}") unless RUN_OUTCOMES.include?(verdict["outcome"])
    error("#{relative(path)}: invalid verdict route #{verdict["route"].inspect}") unless RUN_ROUTES.include?(verdict["route"])
    if verdict["outcome"] != "not-run" && run["status"] != "sealed"
      error("#{relative(path)}: assessed run must be sealed")
    end
    activated = run.dig("assessment", "skill_execution", "activated")
    followed = run.dig("assessment", "skill_execution", "followed")
    acceptance_outcome = run.dig("assessment", "acceptance", "outcome")
    comparison_outcome = run.dig("assessment", "comparison", "outcome")
    error("#{relative(path)}: invalid activated assessment") unless %w[unknown yes no not-applicable].include?(activated)
    error("#{relative(path)}: invalid followed assessment") unless %w[unknown yes partial no not-applicable].include?(followed)
    error("#{relative(path)}: invalid acceptance outcome") unless %w[not-assessed met unmet inconclusive].include?(acceptance_outcome)
    error("#{relative(path)}: invalid comparison outcome") unless %w[not-assessed improved preserved unchanged regressed incomparable].include?(comparison_outcome)
    if verdict["outcome"] == "passed"
      error("#{relative(path)}: passing run must use route none") unless verdict["route"] == "none"
      if evaluation_kind == "negative-trigger"
        error("#{relative(path)}: passing negative-trigger run must not activate the Skill") unless run.dig("assessment", "skill_execution", "activated") == "no"
        unless %w[yes not-applicable].include?(run.dig("assessment", "skill_execution", "followed"))
          error("#{relative(path)}: passing negative-trigger run must mark the trigger boundary followed or following as not-applicable")
        end
      else
        error("#{relative(path)}: passing run did not activate when required") unless %w[yes not-applicable].include?(run.dig("assessment", "skill_execution", "activated"))
        error("#{relative(path)}: passing run did not follow the Skill") unless run.dig("assessment", "skill_execution", "followed") == "yes"
      end
      error("#{relative(path)}: passing run did not meet acceptance") unless run.dig("assessment", "acceptance", "outcome") == "met"
      error("#{relative(path)}: passing run lacks improvement or preservation") unless %w[improved preserved].include?(run.dig("assessment", "comparison", "outcome"))
    elsif verdict["outcome"] == "failed"
      error("#{relative(path)}: failed run needs a diagnostic route") if verdict["route"] == "none"
    end
    if solution["implementation_shape"] == "single"
      error("#{relative(path)}: single run contains composite candidate fields") if run.dig("candidate", "composition_sha256") || run.dig("candidate", "component_revisions")
    else
      error("#{relative(path)}: missing composition_sha256") unless run.dig("candidate", "composition_sha256") == solution["composition_sha256"]
      validate_component_revisions(path, run, solution_dir)
    end
  end

  def validate_run_evidence_refs(path, run)
    observation_paths = Array(run.dig("observation", "artifacts")).map { |item| item["path"] if item.is_a?(Hash) }.compact
    baseline_artifacts = []
    Array(run.dig("assessment", "comparison", "baseline_refs")).each do |ref|
      baseline_path = verify_ref(@root, ref, "#{relative(path)} evidence baseline")
      next unless baseline_path
      baseline = read_yaml(baseline_path, "evidence baseline")
      next unless baseline
      Array(baseline.dig("observation", "artifacts")).each do |artifact|
        next unless artifact.is_a?(Hash) && nonempty?(artifact["path"])
        baseline_artifacts << baseline_path.dirname.join(artifact["path"]).cleanpath
      end
    end
    groups = {
      "skill_execution" => run.dig("assessment", "skill_execution", "evidence_refs"),
      "acceptance" => run.dig("assessment", "acceptance", "evidence_refs"),
      "comparison" => run.dig("assessment", "comparison", "evidence_refs"),
      "verdict" => run.dig("verdict", "evidence_refs")
    }
    groups.each do |label, refs|
      unless refs.is_a?(Array)
        error("#{relative(path)} #{label}.evidence_refs: expected list")
        next
      end
      refs.each do |ref|
        external = ref.is_a?(String) && ref.start_with?("external:") && ref.length > "external:".length
        observed = observation_paths.include?(ref)
        baseline = ref.is_a?(String) && baseline_artifacts.include?(path.dirname.join(ref).cleanpath)
        error("#{relative(path)} #{label}.evidence_refs: unresolved evidence #{ref.inspect}") unless external || observed || baseline
      end
    end
  end

  def validate_component_revisions(path, run, solution_dir)
    composition = read_yaml(solution_dir.join("composition.yaml"), "composition for run")
    return unless composition
    component_ids = Array(composition["components"]).map { |item| item["id"] if item.is_a?(Hash) }.compact
    revisions = run.dig("candidate", "component_revisions")
    unless revisions.is_a?(Array) && !revisions.empty?
      error("#{relative(path)}: missing component_revisions")
      return
    end
    revision_ids = unique_ids(revisions, "#{relative(path)} component_revisions")
    missing = component_ids - revision_ids
    extra = revision_ids - component_ids
    error("#{relative(path)}: missing component revisions #{missing.join(", ")}") unless missing.empty?
    error("#{relative(path)}: unknown component revisions #{extra.join(", ")}") unless extra.empty?
    snapshot_root = path.dirname.join(run.dig("candidate", "snapshot_path").to_s)
    full_manifest = Array(run.dig("candidate", "file_manifest")).each_with_object({}) do |entry, memo|
      memo[entry["path"]] = entry["sha256"] if entry.is_a?(Hash)
    end
    revisions.each do |item|
      next unless item.is_a?(Hash)
      label = "#{relative(path)} component revision #{item["id"]}"
      validate_allowed_keys(item, %w[id revision snapshot_path file_manifest], label)
      error("#{label}: revision must be a positive integer") unless item["revision"].is_a?(Integer) && item["revision"] > 0
      expected_prefix = "skills/#{item["id"]}/"
      error("#{label}: snapshot_path must be #{expected_prefix}") unless item["snapshot_path"] == expected_prefix
      component_root = snapshot_root.join(item["snapshot_path"].to_s)
      verify_manifest(component_root, item["file_manifest"], "#{label} manifest", complete: true)
      Array(item["file_manifest"]).each do |entry|
        next unless entry.is_a?(Hash)
        full_path = "#{expected_prefix}#{entry["path"]}"
        error("#{label}: component file is absent or differs in complete bundle manifest: #{full_path}") unless full_manifest[full_path] == entry["sha256"]
      end
    end
  end

  def evaluation_case_declared?(evaluation_case, run, solution_dir, solution)
    scope = run["scope"]
    target = run.dig("evaluation", "target_ref")
    if scope == "root"
      paths = [@root.join("evaluation/cases.yaml")]
      paths.concat(@root.glob("evaluation/revisions/**/cases.yaml"))
    else
      folder = {"component" => "components", "interface" => "interfaces", "path" => "paths"}[scope]
      return false unless folder && nonempty?(target)
      base = solution_dir.join("evaluation", folder, target)
      paths = [base.join("cases.yaml")]
      paths.concat(base.glob("revisions/**/cases.yaml"))
    end
    paths.select(&:file?).any? do |suite_path|
      suite = read_yaml(suite_path, "evaluation suite")
      next false unless suite && valid_preserved_suite_for_run?(suite_path, suite, run, solution_dir, solution)
      Array(suite["cases"]).any? { |item| item == evaluation_case }
    end
  end

  def valid_preserved_suite_for_run?(suite_path, suite, run, solution_dir, solution)
    return false unless suite["status"] == "ready"
    verify_sidecar(suite_path)
    error("#{relative(suite_path)}: revision must be a positive integer") unless suite["revision"].is_a?(Integer) && suite["revision"] > 0
    revision_dir = suite_path.each_filename.to_a.reverse.find { |part| part.match?(/\Arevision-\d{3}\z/) }
    if revision_dir && revision_dir != format("revision-%03d", suite["revision"].to_i)
      error("#{relative(suite_path)}: revision does not match revision directory")
    end
    if run["scope"] == "root"
      error("#{relative(suite_path)}: unsupported root evaluation schema") unless suite["schema_version"] == "0.3"
      error("#{relative(suite_path)}: problem_ref does not match the tested solution") unless suite["problem_ref"] == solution["problem_ref"] && known_problem_ref?(suite["problem_ref"], read_yaml(@root.join("skill-problem-content.yaml"), "current problem for suite"))
    else
      error("#{relative(suite_path)}: unsupported scoped evaluation schema") unless suite["schema_version"] == "0.2"
      error("#{relative(suite_path)}: scope mismatch") unless suite["scope"] == run["scope"]
      error("#{relative(suite_path)}: target_ref mismatch") unless suite["target_ref"] == run.dig("evaluation", "target_ref")
      unless suite.dig("solution_ref", "solution_id") == solution["solution_id"] && suite.dig("solution_ref", "sha256") == digest(solution_dir.join("solution.yaml"))
        error("#{relative(suite_path)}: solution_ref mismatch")
      end
      error("#{relative(suite_path)}: composition digest mismatch") unless suite["composition_sha256"] == solution["composition_sha256"]
    end
    Array(suite["cases"]).each do |item|
      next unless item.is_a?(Hash)
      validate_allowed_keys(item, %w[id kind source_ref request provided_artifacts baseline_refs observable_pass_condition comparison_condition protected_behavior evaluator_context], "#{relative(suite_path)} case #{item["id"]}")
      error("#{relative(suite_path)} case #{item["id"]}: invalid kind") unless SCENARIO_KINDS.include?(item["kind"])
      %w[source_ref request].each { |key| error("#{relative(suite_path)} case #{item["id"]}: missing #{key}") unless nonempty?(item[key]) }
      error("#{relative(suite_path)} case #{item["id"]}: missing pass condition") unless nonempty?(item["observable_pass_condition"])
      error("#{relative(suite_path)} case #{item["id"]}: missing comparison condition") unless nonempty?(item["comparison_condition"])
      verify_manifest(@root, item["provided_artifacts"], "#{relative(suite_path)} case #{item["id"]} provided_artifacts") unless Array(item["provided_artifacts"]).empty?
      Array(item["baseline_refs"]).each_with_index { |ref, index| verify_ref(@root, ref, "#{relative(suite_path)} case #{item["id"]} baseline_refs[#{index}]") }
    end
    unique_ids(suite["cases"], "#{relative(suite_path)} cases")
    true
  end

  def validate_solution_result(dir, solution)
    path = dir.join("result.yaml")
    return unless path.file?
    result = read_yaml(path, "solution result")
    return unless result
    return if result["schema_version"] == "0.3"
    unless result["schema_version"] == "0.4"
      error("#{relative(path)}: unsupported schema_version #{result["schema_version"].inspect}")
      return
    end
    validate_allowed_keys(result, %w[schema_version solution_id verdict solution_ref tested_candidate failure_class conclusion preserved_findings lessons_for_next_solution known_limits transition], relative(path))
    tested_candidate = result["tested_candidate"] || {}
    validate_allowed_keys(tested_candidate, %w[revision runs file_manifest composition_sha256 component_revisions], "#{relative(path)} tested_candidate")
    error("#{relative(path)}: invalid verdict #{result["verdict"].inspect}") unless SOLUTION_VERDICTS.include?(result["verdict"])
    error("#{relative(path)}: invalid failure_class #{result["failure_class"].inspect}") unless FAILURE_CLASSES.include?(result["failure_class"])
    verify_sidecar(path)
    error("#{relative(path)}: tested candidate revision must be a positive integer") unless result.dig("tested_candidate", "revision").is_a?(Integer) && result.dig("tested_candidate", "revision") > 0
    error("#{relative(path)}: solution_id mismatch") unless result["solution_id"] == solution["solution_id"]
    error("#{relative(path)}: solution_ref mismatch") unless result.dig("solution_ref", "sha256") == digest(dir.join("solution.yaml"))
    if solution["implementation_shape"] == "single"
      if tested_candidate.key?("composition_sha256") || tested_candidate.key?("component_revisions")
        error("#{relative(path)}: single result contains composite-only tested_candidate fields")
      end
    else
      error("#{relative(path)}: composite result lacks composition_sha256") unless tested_candidate["composition_sha256"] == solution["composition_sha256"]
      error("#{relative(path)}: composite result lacks component_revisions") unless tested_candidate["component_revisions"].is_a?(Array) && !tested_candidate["component_revisions"].empty?
    end
    run_refs = result.dig("tested_candidate", "runs")
    all_runs = []
    if run_refs.is_a?(Hash)
      run_refs.each do |scope, refs|
        unless %w[root component interface path].include?(scope)
          error("#{relative(path)}: invalid run scope group #{scope.inspect}")
          next
        end
        Array(refs).each { |ref| all_runs << [scope, ref] }
      end
    else
      error("#{relative(path)}: tested_candidate.runs must be a mapping")
    end
    revisions = []
    manifests = []
    component_revision_sets = []
    run_records = []
    all_runs.each_with_index do |(scope, ref), index|
      run_path = verify_ref(dir, ref, "#{relative(path)} run ref #{index}")
      next unless run_path
      unless run_path.to_s.start_with?("#{dir.join("results").expand_path}#{File::SEPARATOR}")
        error("#{relative(path)} run ref #{index}: run is outside this solution's results directory")
      end
      run = read_yaml(run_path, "accepted run")
      next unless run
      malformed_sections = %w[solution_ref candidate evaluation verdict].reject { |name| run[name].is_a?(Hash) }
      if run["evaluation"].is_a?(Hash) && !run.dig("evaluation", "snapshot").is_a?(Hash)
        malformed_sections << "evaluation.snapshot"
      end
      unless malformed_sections.empty?
        error("#{relative(path)} run ref #{index}: malformed run sections #{malformed_sections.join(", ")}")
        next
      end
      unless run.dig("solution_ref", "solution_id") == solution["solution_id"] && run.dig("solution_ref", "sha256") == digest(dir.join("solution.yaml"))
        error("#{relative(path)} run ref #{index}: run belongs to another solution")
      end
      error("#{relative(path)} run ref #{index}: scope #{run["scope"].inspect} does not match #{scope.inspect} group") unless run["scope"] == scope
      revisions << run.dig("candidate", "revision")
      manifests << run.dig("candidate", "file_manifest")
      component_revision_sets << run.dig("candidate", "component_revisions") if solution["implementation_shape"] == "composite"
      snapshot_path = run_path.dirname.join(run.dig("evaluation", "snapshot", "path").to_s)
      snapshot_case = snapshot_path.file? ? read_yaml(snapshot_path, "result run evaluation snapshot") : nil
      run_records << {"scope" => scope, "target_ref" => run.dig("evaluation", "target_ref"), "run" => run, "case" => snapshot_case}
      if result["verdict"] == "accepted"
        error("#{relative(path)}: accepted result references non-passing run #{relative(run_path)}") unless run.dig("verdict", "outcome") == "passed"
      end
    end
    if result["verdict"] == "accepted"
      error("#{relative(path)}: accepted result has no root runs") if Array(run_refs && run_refs["root"]).empty?
      error("#{relative(path)}: accepted runs mix candidate revisions") unless revisions.uniq == [result.dig("tested_candidate", "revision")]
      error("#{relative(path)}: accepted runs mix candidate manifests") unless manifests.uniq.length <= 1
      error("#{relative(path)}: accepted candidate manifest mismatch") unless manifests.empty? || manifests.first == result.dig("tested_candidate", "file_manifest")
      validate_root_case_coverage(path, solution, run_records)
      validate_composite_acceptance(path, result, solution, dir, run_records, component_revision_sets) if solution["implementation_shape"] == "composite"
    end
    if result["verdict"] == "superseded"
      transition = result["transition"]
      unless transition.is_a?(Hash) && %w[decomposition-required composition-revision-required].include?(transition["reason"]) && nonempty?(transition["successor_solution_id"])
        error("#{relative(path)}: superseded result needs a valid transition")
      end
    elsif result.key?("transition")
      error("#{relative(path)}: transition is only valid for superseded results")
    end
  end

  def validate_root_case_coverage(result_path, solution, run_records)
    current_path = @root.join("evaluation/cases.yaml")
    candidates = [current_path] + @root.glob("evaluation/revisions/**/cases.yaml")
    matching = candidates.select(&:file?).map do |suite_path|
      suite = read_yaml(suite_path, "root acceptance suite")
      next unless suite && suite["status"] == "ready" && suite["schema_version"] == "0.3" && suite["problem_ref"] == solution["problem_ref"]
      probe = {"scope" => "root", "evaluation" => {"target_ref" => "root"}}
      next unless valid_preserved_suite_for_run?(suite_path, suite, probe, result_path.dirname, solution)
      [suite_path, suite]
    end.compact
    if matching.empty?
      error("#{relative(result_path)}: accepted solution has no ready root evaluation suite for its problem revision")
      return
    end
    authoritative = if matching.any? { |path, _suite| path == current_path }
      matching.find { |path, _suite| path == current_path }
    else
      matching.max_by { |_path, suite| suite["revision"] }
    end
    Array(authoritative[1]["cases"]).each do |required_case|
      covered = run_records.any? do |record|
        record["scope"] == "root" && record["run"].dig("verdict", "outcome") == "passed" && record["case"] == required_case
      end
      error("#{relative(result_path)}: accepted solution lacks a passing root run for evaluation case #{required_case["id"]}") unless covered
    end
  end

  def validate_composite_acceptance(path, result, solution, dir, run_records, component_revision_sets)
    composition_path = dir.join("composition.yaml")
    composition = read_yaml(composition_path, "composition for accepted result")
    return unless composition
    error("#{relative(path)}: accepted composition digest mismatch") unless result.dig("tested_candidate", "composition_sha256") == digest(composition_path)
    result_components = result.dig("tested_candidate", "component_revisions")
    error("#{relative(path)}: accepted component revisions are missing") unless result_components.is_a?(Array) && !result_components.empty?
    unless component_revision_sets.empty?
      error("#{relative(path)}: accepted runs mix component revisions") unless component_revision_sets.uniq.length == 1
      error("#{relative(path)}: accepted component revisions mismatch") unless component_revision_sets.first == result_components
    end

    required = {
      "component" => Array(composition["components"]).select { |item| item.is_a?(Hash) && item["source"] == "generated" }.map { |item| item["id"] },
      "interface" => Array(composition["edges"]).map { |item| item["id"] if item.is_a?(Hash) }.compact,
      "path" => Array(composition["paths"]).map { |item| item["id"] if item.is_a?(Hash) }.compact
    }
    folders = {"component" => "components", "interface" => "interfaces", "path" => "paths"}
    required.each do |scope, targets|
      targets.each do |target|
        suite_path = dir.join("evaluation", folders[scope], target, "cases.yaml")
        suite = read_yaml(suite_path, "required #{scope} suite #{target}")
        unless suite && suite["status"] == "ready" && verify_sidecar(suite_path)
          error("#{relative(path)}: accepted composite lacks ready #{scope} suite for #{target}")
          next
        end
        Array(suite["cases"]).each do |required_case|
          matched = run_records.any? do |record|
            record["scope"] == scope && record["target_ref"] == target && record["run"].dig("verdict", "outcome") == "passed" && record["case"] == required_case
          end
          error("#{relative(path)}: accepted composite lacks passing #{scope} run for #{target} case #{required_case["id"]}") unless matched
        end
      end
    end
  end

  def validate_task_result(problem)
    path = @root.join("result.yaml")
    return unless path.file?
    result = read_yaml(path, "task result")
    return unless result
    if result["schema_version"] == "0.2" && result["outcome"] == "no-skill-needed"
      validate_no_skill_result(path, result, problem)
      return
    elsif result["schema_version"] != "0.4"
      error("result.yaml: unsupported schema_version #{result["schema_version"].inspect}")
      return
    end
    verify_sidecar(path)
    validate_allowed_keys(result, %w[schema_version outcome problem_ref attempts accepted_solution artifact known_limits remaining_uncertainty], "result.yaml")
    error("result.yaml: problem_ref mismatch") unless result.dig("problem_ref", "revision") == problem["revision"] && result.dig("problem_ref", "sha256") == digest(@root.join("skill-problem-content.yaml"))
    expected_outcome = Array(problem["existing_skills"]).empty? ? "skill-created" : "skill-updated"
    unless result["outcome"] == expected_outcome
      error("result.yaml: invalid outcome #{result["outcome"].inspect}")
      return
    end
    attempts = Array(result["attempts"])
    error("result.attempts: must be nonempty") if attempts.empty?
    accepted_results = []
    attempts.each_with_index do |attempt, index|
      unless attempt.is_a?(Hash)
        error("result.attempts[#{index}]: expected mapping")
        next
      end
      validate_allowed_keys(attempt, %w[solution_id verdict result], "result.attempts[#{index}]")
      error("result.attempts[#{index}]: invalid verdict") unless SOLUTION_VERDICTS.include?(attempt["verdict"])
      result_path = verify_ref(@root, attempt["result"], "result.attempts[#{index}]")
      next unless result_path
      attempt_result = read_yaml(result_path, "attempt result")
      next unless attempt_result
      error("result.attempts[#{index}]: solution_id mismatch") unless attempt_result["solution_id"] == attempt["solution_id"]
      error("result.attempts[#{index}]: verdict mismatch") unless attempt_result["verdict"] == attempt["verdict"]
      accepted_results << [attempt, attempt_result, result_path] if attempt["verdict"] == "accepted"
    end
    accepted = result["accepted_solution"] || {}
    selected = accepted_results.select { |attempt, _attempt_result, _path| attempt["solution_id"] == accepted["solution_id"] }
    error("result.accepted_solution: must identify exactly one accepted attempt") unless selected.length == 1
    solution_dir = @root.join(accepted["solution_id"].to_s)
    solution_path = solution_dir.join("solution.yaml")
    accepted_solution = read_yaml(solution_path, "accepted solution")
    if accepted_solution
      error("result.accepted_solution: solution digest mismatch") unless accepted["solution_sha256"] == digest(solution_path)
      error("result.accepted_solution: solution does not bind the current problem revision") unless current_problem_ref?(accepted_solution["problem_ref"], problem)
    end
    artifact = result["artifact"] || {}
    validate_allowed_keys(result["accepted_solution"], %w[solution_id solution_sha256], "result.accepted_solution")
    validate_allowed_keys(artifact, %w[shape path source file_manifest composition_sha256], "result.artifact")
    source = verify_ref(@root, artifact["source"], "result.artifact.source")
    verify_manifest(@root.join(artifact["path"].to_s), artifact["file_manifest"], "result.artifact.file_manifest", complete: true)
    if accepted_solution
      error("result.artifact.shape: does not match accepted solution") unless artifact["shape"] == accepted_solution["implementation_shape"]
      expected_path = artifact["shape"] == "single" ? "skill/" : "bundle/"
      error("result.artifact.path: expected #{expected_path}") unless artifact["path"] == expected_path
      if artifact["shape"] == "single"
        error("result.artifact: single artifact contains composition_sha256") if artifact.key?("composition_sha256")
      else
        error("result.artifact: composite composition_sha256 mismatch") unless artifact["composition_sha256"] == accepted_solution["composition_sha256"]
      end
    end
    if source
      source_run = read_yaml(source, "promoted source run")
      if source_run
        malformed_sections = %w[solution_ref candidate verdict].reject { |name| source_run[name].is_a?(Hash) }
        if malformed_sections.empty?
          error("result.artifact.source: expected a passing current test run") unless source_run["schema_version"] == "0.4" && source_run.dig("verdict", "outcome") == "passed"
          error("result.artifact.source: candidate manifest differs from promoted artifact") unless source_run.dig("candidate", "file_manifest") == artifact["file_manifest"]
          error("result.artifact.source: run belongs to another solution") unless source_run.dig("solution_ref", "solution_id") == accepted["solution_id"]
        else
          error("result.artifact.source: malformed run sections #{malformed_sections.join(", ")}")
        end
      end
      if selected.length == 1
        accepted_result = selected.first[1]
        root_refs = Array(accepted_result.dig("tested_candidate", "runs", "root"))
        root_paths = root_refs.map { |ref| solution_dir.join(ref["path"].to_s).cleanpath }
        error("result.artifact.source: run is not cited by the accepted solution result") unless root_paths.include?(source.cleanpath)
        error("result.artifact.file_manifest: differs from accepted solution result") unless accepted_result.dig("tested_candidate", "file_manifest") == artifact["file_manifest"]
      end
    end
  end

  def validate_no_skill_result(path, result, problem)
    validate_allowed_keys(result, %w[schema_version outcome problem_ref reconsider_when], "result.yaml")
    verify_sidecar(path)
    error("result.yaml: problem_ref mismatch") unless result.dig("problem_ref", "revision") == problem["revision"] && result.dig("problem_ref", "sha256") == digest(@root.join("skill-problem-content.yaml"))
    error("result.yaml: problem does not dispose to no-skill-needed") unless problem.dig("skill_decision", "disposition") == "no-skill-needed"
    error("result.yaml: no-skill result requires a sealed problem") unless problem["status"] == "sealed"
    error("result.yaml: reconsider_when must be a list") unless result["reconsider_when"].is_a?(Array)
    %w[skill bundle].each { |name| error("result.yaml: #{name}/ must not exist for no-skill-needed") if @root.join(name).exist? }
    solutions = @root.children.select { |child| child.directory? && child.basename.to_s.match?(/\Asolution-\d{3}\z/) }
    error("result.yaml: solution directories must not exist for no-skill-needed") unless solutions.empty?
  end

  def finish(kind)
    if errors.empty?
      if kind == :legacy
        puts "SUPPORTED LEGACY workspace schema_version #{@legacy_version}"
      elsif kind == :current
        puts "VALID current workspace schema_version 0.6"
      end
      true
    else
      warn errors.join("\n")
      false
    end
  end
end

if ARGV.length != 1
  warn "Usage: validate_workspace.rb <.skillcreator/problem-directory>"
  exit 2
end

validator = WorkspaceValidator.new(ARGV.first)
exit(validator.validate ? 0 : 1)
