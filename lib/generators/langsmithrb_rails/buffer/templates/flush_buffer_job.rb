# frozen_string_literal: true

module Langsmith
  # Job for flushing the LangSmith buffer
  class FlushBufferJob < ApplicationJob
    queue_as :langsmith

    # Maximum number of traces to process in a single job
    BATCH_SIZE = 100

    # Process the job
    # @param retry_failed [Boolean] Whether to retry failed traces
    def perform(retry_failed: false)
      # Get pending traces
      traces = LangsmithRunBuffer.pending.limit(BATCH_SIZE)
      process_traces(traces)

      # Get failed traces if requested
      if retry_failed
        traces = LangsmithRunBuffer.ready_to_retry.limit(BATCH_SIZE)
        process_traces(traces)
      end
    end

    private

    # Process a batch of traces
    # @param traces [ActiveRecord::Relation] Traces to process
    def process_traces(traces)
      traces.find_each do |trace|
        begin
          trace.send_to_langsmith
        rescue => e
          trace.mark_failed(e.message)
          Rails.logger.error("Failed to send trace #{trace.id}: #{e.message}")
        end
      end
    end
  end
end
