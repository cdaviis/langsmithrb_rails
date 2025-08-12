# frozen_string_literal: true

require "yaml"
require "ostruct"

module LangsmithrbRails
  # Configuration class for LangsmithrbRails
  class Config
    # Default configuration values
    DEFAULTS = {
      api_url: "https://api.smith.langchain.com",
      project: nil,
      api_key: ENV["LANGSMITH_API_KEY"],
      sampling_rate: ENV.fetch("LANGSMITH_SAMPLING", "0.1").to_f,
      redact_by_default: true,
      timeout_seconds: 3.0,
      open_timeout_seconds: 1.0,
      env: ENV["RAILS_ENV"] || "development",
      enabled: false
    }.freeze

    class << self
      # Load configuration from YAML file and environment variables
      # @param rails_root [Pathname] Rails root path
      # @return [OpenStruct] Configuration object
      def load!(rails_root: Rails.root)
        file = rails_root.join("config/langsmith.yml")
        yml = File.exist?(file) ? YAML.load_file(file) : {}
        env = (ENV["RAILS_ENV"] || "development").to_s
        @config = OpenStruct.new(DEFAULTS.merge(yml.fetch(env, {})))
        
        # Override with environment variables if present
        @config.api_key = ENV["LANGSMITH_API_KEY"] if ENV["LANGSMITH_API_KEY"]
        @config.project = ENV["LANGSMITH_PROJECT"] if ENV["LANGSMITH_PROJECT"]
        @config.enabled = @config.api_key.present? unless ENV.key?("LANGSMITH_ENABLED")
        @config.enabled = ENV["LANGSMITH_ENABLED"] == "true" if ENV.key?("LANGSMITH_ENABLED")
        
        @config
      end

      # Access configuration values
      # @param key [Symbol] Configuration key
      # @return [Object] Configuration value
      def [](key)
        @config&.send(key)
      end

      # Set configuration values
      # @param key [Symbol] Configuration key
      # @param value [Object] Configuration value
      # @return [Object] Configuration value
      def set(key, value)
        @config&.send("#{key}=", value)
      end

      # Get current configuration
      # @return [OpenStruct] Configuration object
      def current
        @config ||= OpenStruct.new(DEFAULTS)
      end
    end

    # For backwards compatibility
    attr_accessor :enabled, :api_key, :project_name

    def initialize
      @enabled = false
      @api_key = nil
      @project_name = nil
    end
  end
end
