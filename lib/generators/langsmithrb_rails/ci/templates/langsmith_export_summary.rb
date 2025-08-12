#!/usr/bin/env ruby
# frozen_string_literal: true

require "json"
require "fileutils"

# Path to the evaluation results
results_path = File.join(Dir.pwd, "tmp/langsmith/last_eval.json")

unless File.exist?(results_path)
  puts "## LangSmith Evaluation Results"
  puts
  puts "⚠️ No evaluation results found. Please run evaluations first."
  exit 0
end

# Load the results
results = JSON.parse(File.read(results_path))

# Generate summary
puts "## LangSmith Evaluation Results"
puts
puts "### Summary"
puts
puts "- **Dataset**: #{results['dataset']}"
puts "- **Target**: #{results['target']}"
puts "- **Experiment**: #{results['experiment']}"
puts "- **Timestamp**: #{results['timestamp']}"
puts "- **Passed**: #{results['summary']['passed']}/#{results['summary']['total']} (#{(results['summary']['passed'].to_f / results['summary']['total'] * 100).round(1)}%)"
puts "- **Average Score**: #{(results['summary']['avg_score'] * 100).round(1)}%"
puts

# Determine overall status
threshold = ENV["LANGSMITH_EVAL_THRESHOLD"] ? ENV["LANGSMITH_EVAL_THRESHOLD"].to_f : 0.7
threshold_percent = (threshold * 100).round(1)

if results['summary']['avg_score'] >= threshold
  puts "✅ **PASSED**: Score exceeds threshold of #{threshold_percent}%"
else
  puts "❌ **FAILED**: Score below threshold of #{threshold_percent}%"
end

puts

# Show top 5 items with lowest scores
puts "### Lowest Scoring Items"
puts

items_with_scores = results['items'].map do |item|
  total_score = 0.0
  item['checks'].each do |_name, check|
    total_score += check['score']
  end
  avg_score = item['checks'].empty? ? 0.0 : (total_score / item['checks'].size)
  
  [item['id'], avg_score, item]
end

items_with_scores.sort_by! { |_, score, _| score }

puts "| ID | Score | Input | Status |"
puts "| --- | --- | --- | --- |"

items_with_scores.first(5).each do |id, score, item|
  input_summary = item['input'].map { |k, v| "#{k}: #{v.to_s[0..30]}..." }.join(", ")
  status = item['passed'] ? "✅" : "❌"
  puts "| #{id} | #{(score * 100).round(1)}% | #{input_summary} | #{status} |"
end

puts

# Link to full results
puts "### Detailed Results"
puts
puts "Full results are available as an artifact in the GitHub Actions workflow."
puts
puts "To view the results locally, run:"
puts
puts "```bash"
puts "cat tmp/langsmith/last_eval.json | jq"
puts "```"
