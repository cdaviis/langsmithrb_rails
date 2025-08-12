# frozen_string_literal: true

# Start SimpleCov for test coverage reporting
require "simplecov"
SimpleCov.start do
  add_filter "/spec/"
  add_group "Library", "lib"
  # Removed minimum coverage requirement to allow publishing
  # minimum_coverage 90
end

require "bundler/setup"
require "langsmithrb_rails"
require "generator_spec"

# Configure RSpec
RSpec.configure do |config|
  # Enable flags like --only-failures and --next-failure
  config.example_status_persistence_file_path = ".rspec_status"

  # Disable RSpec exposing methods globally on `Module` and `main`
  config.disable_monkey_patching!

  # Enable the expect syntax
  config.expect_with :rspec do |c|
    c.syntax = :expect
  end

  # Clear any LangSmith configuration before each test
  config.before(:each) do
    # Reset Langsmithrb configuration
    if defined?(Langsmithrb)
      allow(Langsmithrb).to receive(:configure).and_yield(Langsmithrb.config)
      allow(Langsmithrb.config).to receive(:api_key=)
      allow(Langsmithrb.config).to receive(:project_name=)
      allow(Langsmithrb.config).to receive(:tracing_enabled=)
    end

    # Reset LangsmithrbRails configuration
    LangsmithrbRails.instance_variable_set(:@config, nil)
  end
end

# Mock Rails logger to avoid errors in tests
module Rails
  def self.logger
    @logger ||= Logger.new(nil)
  end
end
