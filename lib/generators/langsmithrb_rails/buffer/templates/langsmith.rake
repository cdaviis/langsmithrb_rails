# frozen_string_literal: true

namespace :langsmith do
  desc "Flush the LangSmith buffer"
  task flush: :environment do
    puts "Flushing LangSmith buffer..."
    
    # Get counts before
    pending_count = LangsmithRunBuffer.pending.count
    failed_count = LangsmithRunBuffer.ready_to_retry.count
    
    # Process pending traces
    Langsmith::FlushBufferJob.new.perform(retry_failed: true)
    
    # Get counts after
    pending_after = LangsmithRunBuffer.pending.count
    failed_after = LangsmithRunBuffer.ready_to_retry.count
    sent_count = pending_count + failed_count - pending_after - failed_after
    
    puts "Sent #{sent_count} traces to LangSmith"
    puts "#{pending_after} traces still pending"
    puts "#{failed_after} traces failed"
  end
  
  desc "Replay traces from a file"
  task :replay, [:file] => :environment do |_t, args|
    file_path = args[:file]
    
    unless file_path && File.exist?(file_path)
      puts "Error: File not found or not specified"
      puts "Usage: rake langsmith:replay[path/to/file.json]"
      exit 1
    end
    
    puts "Replaying traces from #{file_path}..."
    
    # Load the file
    traces = JSON.parse(File.read(file_path))
    
    # Create buffer entries
    traces.each do |trace|
      LangsmithRunBuffer.create!(
        name: trace["name"] || "replayed_trace",
        run_type: trace["run_type"] || "llm",
        status: "pending",
        request_id: trace["request_id"],
        user_ref: trace["user_ref"],
        run_id: trace["run_id"],
        parent_run_id: trace["parent_run_id"],
        started_at: trace["started_at"],
        ended_at: trace["ended_at"],
        meta: trace["meta"] || {},
        payload: trace,
        error: nil,
        retry_count: 0
      )
    end
    
    puts "Created #{traces.size} buffer entries"
    puts "Run rake langsmith:flush to send them to LangSmith"
  end
  
  desc "Clean up old sent traces"
  task cleanup: :environment do
    # Delete traces that were sent more than 7 days ago
    cutoff_date = 7.days.ago
    count = LangsmithRunBuffer.sent.where("updated_at < ?", cutoff_date).delete_all
    
    puts "Deleted #{count} old traces from the buffer"
  end
end
