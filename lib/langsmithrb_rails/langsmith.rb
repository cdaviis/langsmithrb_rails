# frozen_string_literal: true

require "langsmithrb"

module LangsmithrbRails
  # LangSmith integration for Rails applications using the langsmithrb gem
  module LangSmith
    class << self
      # Configure LangSmith tracing
      # This method sets up LangSmith tracing using the langsmithrb gem
      # @param api_key [String] LangSmith API key
      # @param project_name [String] Optional project name for LangSmith traces
      # @param tracing [Boolean] Whether to enable tracing (default: true)
      def configure(api_key:, project_name: nil, tracing: true)
        Langsmithrb.configure do |config|
          config.api_key = api_key
          config.project_name = project_name if project_name
          config.tracing_enabled = tracing
        end
      end

      # Check if LangSmith tracing is enabled
      # @return [Boolean] Whether LangSmith tracing is enabled
      def enabled?
        Langsmithrb.config.tracing_enabled && !Langsmithrb.config.api_key.nil?
      end

      # Get the current LangSmith project name
      # @return [String, nil] The current LangSmith project name or nil if not set
      def project_name
        Langsmithrb.config.project_name
      end
    end
  end
end
