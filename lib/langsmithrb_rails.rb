# frozen_string_literal: true

require "langsmithrb"
require "rails"

require_relative "langsmithrb_rails/version"
require_relative "langsmithrb_rails/config"
require_relative "langsmithrb_rails/client"
require_relative "langsmithrb_rails/redactor"
require_relative "langsmithrb_rails/langsmith"
require_relative "langsmithrb_rails/railtie" if defined?(Rails)

# LangsmithRails provides integration with LangSmith for Rails applications
module LangsmithrbRails
  class << self
    # Configure LangsmithrbRails
    # @yield [config] Configuration block
    # @yieldparam config [LangsmithrbRails::Config] Configuration object
    # @return [LangsmithrbRails::Config] Configuration object
    def configure
      yield config if block_given?
      config
    end

    # Get the current configuration
    # @return [LangsmithrbRails::Config] Configuration object
    def config
      @config ||= Config.new
    end
  end
end
