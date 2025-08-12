# frozen_string_literal: true

# Concern for adding LangSmith tracing to background jobs
module LangsmithTracedJob
  extend ActiveSupport::Concern

  included do
    # Add around_perform callback to trace job execution
    around_perform do |job, block|
      # Skip tracing if sampling rate check fails
      if rand > LangsmithrbRails::Config[:sampling_rate]
        block.call
        return
      end

      # Extract parent run ID from arguments or Current
      parent_run_id = extract_parent_run_id(job.arguments)

      # Create metadata for the trace
      meta = {
        job_class: job.class.name,
        job_id: job.job_id,
        queue_name: job.queue_name,
        env: LangsmithrbRails::Config[:env]
      }

      # Add arguments if not sensitive
      unless LangsmithrbRails::Config[:redact_job_arguments]
        meta[:arguments] = LangsmithrbRails::Redactor.scrub(job.arguments)
      end

      # Create a client
      client = LangsmithrbRails::Client.new

      # Get the start time
      started = Time.now

      # Create the run
      run_payload = {
        name: "#{job.class.name}#perform",
        run_type: "job",
        meta: meta.merge(started_at: started.iso8601),
        parent_run_id: parent_run_id
      }

      create_response = send_trace("create", nil, run_payload)
      run_id = create_response&.dig(:body, "id")

      # Store the run ID in thread local for nested traces
      Thread.current[:langsmith_run_id] = run_id if run_id

      # Execute the job
      result = block.call

      # Update the run with completion
      if run_id
        send_trace("update", run_id, {
          ended_at: Time.now.iso8601,
          output: { status: "completed" }
        })
      end

      # Clean up thread local
      Thread.current[:langsmith_run_id] = nil

      # Return the result
      result
    rescue => e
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

      # Clean up thread local
      Thread.current[:langsmith_run_id] = nil

      # Re-raise the original error
      raise
    end
  end

  private

  # Extract parent run ID from job arguments or Current
  # @param arguments [Array] Job arguments
  # @return [String, nil] Parent run ID
  def extract_parent_run_id(arguments)
    # Check if any argument is a hash with a langsmith_run_id key
    arguments.each do |arg|
      if arg.is_a?(Hash) && arg.key?(:langsmith_run_id)
        return arg[:langsmith_run_id]
      end
    end

    # Check if Current has a langsmith_run_id
    if defined?(Current) && Current.respond_to?(:langsmith_run_id) && Current.langsmith_run_id
      return Current.langsmith_run_id
    end

    # Fall back to thread local
    Thread.current[:langsmith_run_id]
  end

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
