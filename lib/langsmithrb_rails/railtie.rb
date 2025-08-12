# frozen_string_literal: true

require "langsmithrb"

module LangsmithrbRails
  # Rails integration for LangsmithrbRails
  class Railtie < Rails::Railtie
    initializer "langsmithrb_rails" do
      # Configure LangSmith if enabled
      if LangsmithrbRails.config.enabled && LangsmithrbRails.config.api_key
        # Configure the langsmithrb gem
        Langsmithrb.configure do |config|
          config.api_key = LangsmithrbRails.config.api_key
          config.project_name = LangsmithrbRails.config.project_name
          config.tracing_enabled = true
        end
        
        # Also configure our wrapper for consistency
        LangsmithrbRails::LangSmith.configure(
          api_key: LangsmithrbRails.config.api_key,
          project_name: LangsmithrbRails.config.project_name,
          tracing: true
        )
        
        Rails.logger.info "LangSmith tracing enabled"
      end
    end

    generators do
      require_relative "generators/langsmithrb_rails/langsmith_generator"
    end
  end
end
