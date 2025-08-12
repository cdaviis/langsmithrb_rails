# frozen_string_literal: true

require "yaml"
require "json"
require "fileutils"

namespace :langsmith do
  desc "Run an evaluation on a dataset"
  task :eval, [:dataset, :target, :experiment_name] => :environment do |_t, args|
    dataset_name = args[:dataset] || "sample"
    target_name = args[:target] || "http"
    experiment_name = args[:experiment_name] || "eval_#{Time.now.strftime('%Y%m%d%H%M%S')}"
    
    puts "Running evaluation with dataset '#{dataset_name}', target '#{target_name}', experiment '#{experiment_name}'"
    
    # Load the dataset
    dataset_path = Rails.root.join("config/langsmith/evals/datasets/#{dataset_name}.yml")
    unless File.exist?(dataset_path)
      puts "Error: Dataset not found at #{dataset_path}"
      exit 1
    end
    
    dataset = YAML.load_file(dataset_path)
    puts "Loaded dataset '#{dataset['name']}' with #{dataset['items'].size} items"
    
    # Load the target
    target_path = Rails.root.join("config/langsmith/evals/targets/#{target_name}.rb")
    unless File.exist?(target_path)
      puts "Error: Target not found at #{target_path}"
      exit 1
    end
    
    # Load all check files
    check_dir = Rails.root.join("config/langsmith/evals/checks")
    Dir.glob(File.join(check_dir, "*.rb")).each do |file|
      require file
    end
    
    # Initialize results
    results = {
      dataset: dataset["name"],
      target: target_name,
      experiment: experiment_name,
      timestamp: Time.now.iso8601,
      items: [],
      summary: {
        total: dataset["items"].size,
        passed: 0,
        failed: 0,
        avg_score: 0.0
      }
    }
    
    # Create target instance
    target_class_name = target_name.capitalize
    target_class = LangsmithrbRails::Evals::Targets.const_get(target_class_name)
    target = target_class.new(ENV["LANGSMITH_EVAL_TARGET_CONFIG"] ? JSON.parse(ENV["LANGSMITH_EVAL_TARGET_CONFIG"]) : {})
    
    # Run evaluations
    dataset["items"].each_with_index do |item, index|
      puts "Evaluating item #{index + 1}/#{dataset['items'].size}: #{item['id']}"
      
      # Run the target
      start_time = Time.now
      response = target.run(item["input"])
      end_time = Time.now
      
      # Run checks
      check_results = run_checks(item["input"], response, item["expected_output"])
      
      # Determine if passed
      passed = check_results.values.any? { |r| r[:passed] }
      
      # Add to results
      results[:items] << {
        id: item["id"],
        input: item["input"],
        expected: item["expected_output"],
        response: response,
        checks: check_results,
        passed: passed,
        duration_ms: ((end_time - start_time) * 1000).to_i,
        metadata: item["metadata"] || {}
      }
      
      # Update summary
      results[:summary][:passed] += 1 if passed
      results[:summary][:failed] += 1 unless passed
    end
    
    # Calculate average score
    total_score = 0.0
    total_checks = 0
    
    results[:items].each do |item|
      item[:checks].each do |_name, check|
        total_score += check[:score]
        total_checks += 1
      end
    end
    
    results[:summary][:avg_score] = total_checks > 0 ? (total_score / total_checks) : 0.0
    
    # Save results
    output_dir = Rails.root.join("tmp/langsmith")
    FileUtils.mkdir_p(output_dir)
    
    output_path = output_dir.join("last_eval.json")
    File.write(output_path, JSON.pretty_generate(results))
    
    # Print summary
    puts "\nEvaluation complete!"
    puts "Dataset: #{dataset['name']}"
    puts "Target: #{target_name}"
    puts "Experiment: #{experiment_name}"
    puts "Results: #{results[:summary][:passed]}/#{results[:summary][:total]} passed (#{(results[:summary][:avg_score] * 100).round(1)}%)"
    puts "Results saved to #{output_path}"
    
    # Exit with error if below threshold
    threshold = ENV["LANGSMITH_EVAL_THRESHOLD"] ? ENV["LANGSMITH_EVAL_THRESHOLD"].to_f : 0.7
    if results[:summary][:avg_score] < threshold
      puts "\nEvaluation failed: score #{(results[:summary][:avg_score] * 100).round(1)}% is below threshold #{(threshold * 100).round(1)}%"
      exit 1
    end
  end
  
  desc "Compare two experiments"
  task :compare, [:exp_a, :exp_b] => :environment do |_t, args|
    exp_a = args[:exp_a]
    exp_b = args[:exp_b]
    
    unless exp_a && exp_b
      puts "Error: Both experiment names are required"
      puts "Usage: rake langsmith:compare[exp_a,exp_b]"
      exit 1
    end
    
    # Load experiment results
    output_dir = Rails.root.join("tmp/langsmith")
    
    exp_a_path = output_dir.join("#{exp_a}.json")
    exp_b_path = output_dir.join("#{exp_b}.json")
    
    unless File.exist?(exp_a_path) && File.exist?(exp_b_path)
      puts "Error: Experiment results not found"
      exit 1
    end
    
    exp_a_results = JSON.parse(File.read(exp_a_path))
    exp_b_results = JSON.parse(File.read(exp_b_path))
    
    # Compare results
    comparison = {
      exp_a: {
        name: exp_a,
        passed: exp_a_results["summary"]["passed"],
        total: exp_a_results["summary"]["total"],
        avg_score: exp_a_results["summary"]["avg_score"]
      },
      exp_b: {
        name: exp_b,
        passed: exp_b_results["summary"]["passed"],
        total: exp_b_results["summary"]["total"],
        avg_score: exp_b_results["summary"]["avg_score"]
      },
      diff: {
        passed: exp_b_results["summary"]["passed"] - exp_a_results["summary"]["passed"],
        avg_score: exp_b_results["summary"]["avg_score"] - exp_a_results["summary"]["avg_score"]
      },
      items: []
    }
    
    # Compare individual items
    exp_a_items = exp_a_results["items"].index_by { |item| item["id"] }
    exp_b_items = exp_b_results["items"].index_by { |item| item["id"] }
    
    all_item_ids = (exp_a_items.keys + exp_b_items.keys).uniq
    
    all_item_ids.each do |id|
      item_a = exp_a_items[id]
      item_b = exp_b_items[id]
      
      next unless item_a && item_b
      
      # Calculate score difference
      score_a = calculate_avg_score(item_a["checks"])
      score_b = calculate_avg_score(item_b["checks"])
      
      comparison[:items] << {
        id: id,
        exp_a: {
          passed: item_a["passed"],
          score: score_a
        },
        exp_b: {
          passed: item_b["passed"],
          score: score_b
        },
        diff: {
          passed: item_b["passed"] != item_a["passed"],
          score: score_b - score_a
        }
      }
    end
    
    # Sort by score difference
    comparison[:items].sort_by! { |item| -item[:diff][:score].abs }
    
    # Save comparison
    comparison_path = output_dir.join("comparison_#{exp_a}_#{exp_b}.json")
    File.write(comparison_path, JSON.pretty_generate(comparison))
    
    # Print summary
    puts "\nComparison complete!"
    puts "Experiment A: #{exp_a} - #{comparison[:exp_a][:passed]}/#{comparison[:exp_a][:total]} passed (#{(comparison[:exp_a][:avg_score] * 100).round(1)}%)"
    puts "Experiment B: #{exp_b} - #{comparison[:exp_b][:passed]}/#{comparison[:exp_b][:total]} passed (#{(comparison[:exp_b][:avg_score] * 100).round(1)}%)"
    puts "Difference: #{comparison[:diff][:passed] >= 0 ? '+' : ''}#{comparison[:diff][:passed]} passed, #{comparison[:diff][:avg_score] >= 0 ? '+' : ''}#{(comparison[:diff][:avg_score] * 100).round(1)}%"
    puts "Results saved to #{comparison_path}"
    
    # Print top differences
    puts "\nTop differences:"
    comparison[:items].first(5).each do |item|
      puts "#{item[:id]}: #{(item[:diff][:score] * 100).round(1)}% #{item[:diff][:score] >= 0 ? 'improvement' : 'regression'}"
    end
  end
  
  private
  
  # Run all available checks on a response
  def run_checks(input, response, expected)
    results = {}
    
    # Find all check classes
    LangsmithrbRails::Evals::Checks.constants.each do |const|
      check_class = LangsmithrbRails::Evals::Checks.const_get(const)
      next unless check_class.respond_to?(:evaluate)
      
      # Run the check
      check_name = const.to_s.underscore
      results[check_name] = check_class.evaluate(input, response, expected)
    end
    
    results
  end
  
  # Calculate average score for an item
  def calculate_avg_score(checks)
    total_score = 0.0
    checks.each do |_name, check|
      total_score += check["score"]
    end
    
    checks.empty? ? 0.0 : (total_score / checks.size)
  end
end
