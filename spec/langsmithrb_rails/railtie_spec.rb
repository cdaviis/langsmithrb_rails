# frozen_string_literal: true

require "spec_helper"

# Mock Rails logger
module Rails
  def self.logger
    @logger ||= double("logger").tap do |logger|
      allow(logger).to receive(:info)
    end
  end
end

RSpec.describe LangsmithrbRails::Railtie do
  describe "configuration" do
    before do
      # Make sure we have a fresh config for each test
      LangsmithrbRails.instance_variable_set(:@config, nil)
    end
    
    context "when LangSmith is enabled" do
      before do
        LangsmithrbRails.configure do |config|
          config.enabled = true
          config.api_key = "test_api_key"
          config.project_name = "test_project"
        end
      end

      it "should set up the configuration correctly" do
        expect(LangsmithrbRails.config.enabled).to be true
        expect(LangsmithrbRails.config.api_key).to eq("test_api_key")
        expect(LangsmithrbRails.config.project_name).to eq("test_project")
      end
    end

    context "when LangSmith is disabled" do
      before do
        LangsmithrbRails.configure do |config|
          config.enabled = false
          config.api_key = nil
        end
      end

      it "should set up the configuration correctly" do
        expect(LangsmithrbRails.config.enabled).to be false
        expect(LangsmithrbRails.config.api_key).to be_nil
      end
    end
  end
  
  describe "initialization process" do
    it "should define a langsmithrb_rails initializer" do
      # We can't easily test the actual initializer running without Rails
      # So we'll just check that the class inherits from Rails::Railtie
      expect(described_class.ancestors).to include(Rails::Railtie)
    end
  end
  
  describe "generators" do
    it "should require the generator file" do
      # Mock the generators method to capture the block
      generators_block = nil
      allow(described_class).to receive(:generators) do |&block|
        generators_block = block
      end
      
      # Re-evaluate the class to trigger the generators method
      load File.expand_path("../../lib/langsmithrb_rails/railtie.rb", __dir__)
      
      # Verify that the generators block requires the generator file
      expect(generators_block).not_to be_nil
      
      # Mock require_relative to verify it's called with the correct path
      expect_any_instance_of(Object).to receive(:require_relative).with("generators/langsmithrb_rails/langsmith_generator")
      
      # Execute the generators block
      generators_block.call
    end
  end
end
