# frozen_string_literal: true

# Concern for adding LangSmith tracing to services
module LangsmithTraced
  extend ActiveSupport::Concern

  class_methods do
    # Trace a block of code with LangSmith
    # @param name [String] Name of the trace
    # @param type [String] Type of the trace (llm, tool, retriever, etc.)
    # @param meta [Hash] Additional metadata for the trace
    # @return [Object] Result of the block
    def trace(name:, type: "llm", meta: {})
      # Skip tracing if sampling rate check fails
      return yield if rand > LangsmithrbRails::Config[:sampling_rate]

      # Get the start time
      started = Time.now

      # Extract and redact input if present
      input = meta.delete(:input)
      input = LangsmithrbRails::Redactor.scrub(input) if input

      # Create a client
      client = LangsmithrbRails::Client.new

      # Prepare the run payload
      run_payload = {
        name: name,
        run_type: type,
        meta: meta.merge(started_at: started.iso8601),
        parent_run_id: Thread.current[:langsmith_run_id]
      }
      run_payload[:input] = input if input

      # Create the run
      create_response = send_trace("create", nil, run_payload)
      run_id = create_response&.dig(:body, "id")

      # Store the previous run ID
      previous_run_id = Thread.current[:langsmith_run_id]
      
      # Set the current run ID for nested traces
      Thread.current[:langsmith_run_id] = run_id if run_id

      # Execute the block
      result = yield

      # Restore the previous run ID
      Thread.current[:langsmith_run_id] = previous_run_id

      # Update the run with the result
      if run_id
        update_payload = { 
          ended_at: Time.now.iso8601
        }
        
        # Add output if present
        if result
          update_payload[:output] = LangsmithrbRails::Redactor.scrub(result)
        end
        
        send_trace("update", run_id, update_payload)
      end

      # Return the result
      result
    rescue => e
      # Restore the previous run ID
      Thread.current[:langsmith_run_id] = previous_run_id

      # Update the run with the error
      if run_id
        begin
          send_trace("update", run_id, {
            ended_at: Time.now.iso8601,
            error: e.message
          })
        rescue => trace_error
          Rails.logger.error("LangSmith error update failed: #{trace_error.message}")
        end
      end

      # Re-raise the original error
      raise
    end

    private

    # Send a trace to LangSmith
    # @param action [String] Action to perform (create or update)
    # @param run_id [String, nil] Run ID for updates
    # @param payload [Hash] Payload to send
    # @return [Hash, nil] Response from LangSmith
    def send_trace(action, run_id, payload)
      # Check if we should use the buffer
      if defined?(LangsmithRunBuffer) && LangsmithrbRails::Config[:use_buffer]
        # Store in buffer
        buffer = LangsmithRunBuffer.new(
          name: payload[:name],
          run_type: payload[:run_type],
          status: "pending",
          request_id: payload.dig(:meta, :request_id),
          user_ref: payload.dig(:meta, :user_ref),
          run_id: run_id,
          parent_run_id: payload[:parent_run_id],
          started_at: payload[:started_at] || payload.dig(:meta, :started_at),
          ended_at: payload[:ended_at],
          meta: payload[:meta],
          payload: payload,
          error: payload[:error]
        )
        buffer.save
        return { body: { "id" => buffer.id } } if action == "create"
        return { status: 200 }
      end

      # Check if we should use a job
      if defined?(LangsmithSendTraceJob)
        if defined?(Sidekiq) && Sidekiq.server?
          # Use Sidekiq directly
          LangsmithSendTraceJob.perform_async(action, run_id, payload)
          return { body: { "id" => SecureRandom.uuid } } if action == "create"
          return { status: 200 }
        elsif Rails.application.config.active_job.queue_adapter == :sidekiq
          # Use ActiveJob with Sidekiq
          LangsmithSendTraceJob.perform_later(action, run_id, payload)
          return { body: { "id" => SecureRandom.uuid } } if action == "create"
          return { status: 200 }
        end
      end

      # Fall back to direct API call
      client = LangsmithrbRails::Client.new
      
      if action == "create"
        client.create_run(payload)
      else
        client.update_run(run_id, payload)
      end
    rescue => e
      Rails.logger.error("LangSmith trace error: #{e.message}")
      nil
    end
  end
end
