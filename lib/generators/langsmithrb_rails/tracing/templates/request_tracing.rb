# frozen_string_literal: true

module LangsmithrbRails
  # Middleware for tracing Rails requests in LangSmith
  class RequestTracing
    def initialize(app)
      @app = app
    end

    def call(env)
      # Skip tracing if sampling rate check fails
      return @app.call(env) if rand > LangsmithrbRails::Config[:sampling_rate]

      req = ActionDispatch::Request.new(env)
      
      # Prepare metadata for the trace
      meta = {
        path: req.path,
        method: req.request_method,
        request_id: req.request_id,
        env: LangsmithrbRails::Config[:env]
      }
      
      # Add user reference if available (and not in development/test)
      if defined?(Current) && Current.respond_to?(:user) && Current.user && !%w[development test].include?(Rails.env)
        # Use a hash of the user ID to avoid sending PII
        meta[:user_ref] = Digest::SHA256.hexdigest(Current.user.id.to_s)
      end
      
      # Create the run in LangSmith
      client = LangsmithrbRails::Client.new
      started = Time.now
      
      # Create the run asynchronously if possible
      run = create_run_async(client, {
        name: "rails_request",
        run_type: "request",
        meta: meta.merge(started_at: started.iso8601)
      })
      
      # Store run ID in thread local for child spans
      Thread.current[:langsmith_run_id] = run&.dig(:body, "id")
      
      # Process the request
      status, headers, body = @app.call(env)
      
      # Update the run asynchronously if possible
      if run&.dig(:body, "id")
        update_run_async(client, run.dig(:body, "id"), {
          ended_at: Time.now.iso8601,
          output: { status: status }
        })
      end
      
      # Clean up thread local
      Thread.current[:langsmith_run_id] = nil
      
      [status, headers, body]
    rescue => e
      # Log error but don't fail the request
      Rails.logger.error("LangSmith tracing error: #{e.message}")
      
      # Clean up thread local
      Thread.current[:langsmith_run_id] = nil
      
      # Continue with the request
      @app.call(env)
    end
    
    private
    
    # Create a run asynchronously
    def create_run_async(client, payload)
      if defined?(Sidekiq) && Sidekiq.server?
        # Use Sidekiq if available
        LangsmithSendTraceJob.perform_async("create", nil, payload)
        nil
      elsif Rails.application.config.active_job.queue_adapter == :sidekiq
        # Use ActiveJob with Sidekiq
        LangsmithSendTraceJob.perform_later("create", nil, payload)
        nil
      else
        # Use a lightweight thread
        Thread.new do
          begin
            client.create_run(payload)
          rescue => e
            Rails.logger.error("LangSmith async create error: #{e.message}")
          end
        end
        
        # Return a synchronous result for the run ID
        client.create_run(payload)
      end
    end
    
    # Update a run asynchronously
    def update_run_async(client, run_id, payload)
      if defined?(Sidekiq) && Sidekiq.server?
        # Use Sidekiq if available
        LangsmithSendTraceJob.perform_async("update", run_id, payload)
      elsif Rails.application.config.active_job.queue_adapter == :sidekiq
        # Use ActiveJob with Sidekiq
        LangsmithSendTraceJob.perform_later("update", run_id, payload)
      else
        # Use a lightweight thread
        Thread.new do
          begin
            client.update_run(run_id, payload)
          rescue => e
            Rails.logger.error("LangSmith async update error: #{e.message}")
          end
        end
      end
    end
  end
end
