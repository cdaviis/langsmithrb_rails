# frozen_string_literal: true

require "spec_helper"
require "ostruct"

# Mock Langsmithrb for testing
module Langsmithrb
  def self.configure
    yield config if block_given?
  end
  
  def self.config
    @config ||= OpenStruct.new(
      api_key: nil,
      project_name: nil,
      tracing_enabled: false
    )
  end
end

RSpec.describe LangsmithrbRails::LangSmith do
  describe ".configure" do
    it "configures Langsmithrb with the provided api_key" do
      expect(Langsmithrb).to receive(:configure).and_yield(Langsmithrb.config)
      expect(Langsmithrb.config).to receive(:api_key=).with("test_api_key")
      described_class.configure(api_key: "test_api_key")
    end

    it "configures Langsmithrb with the provided project_name" do
      expect(Langsmithrb).to receive(:configure).and_yield(Langsmithrb.config)
      expect(Langsmithrb.config).to receive(:project_name=).with("test_project")
      described_class.configure(api_key: "test_api_key", project_name: "test_project")
    end
    
    it "does not set project_name if not provided" do
      expect(Langsmithrb).to receive(:configure).and_yield(Langsmithrb.config)
      expect(Langsmithrb.config).not_to receive(:project_name=)
      described_class.configure(api_key: "test_api_key", project_name: nil)
    end

    it "configures Langsmithrb with tracing enabled" do
      expect(Langsmithrb).to receive(:configure).and_yield(Langsmithrb.config)
      expect(Langsmithrb.config).to receive(:tracing_enabled=).with(true)
      described_class.configure(api_key: "test_api_key", tracing: true)
    end
    
    it "configures Langsmithrb with tracing disabled" do
      expect(Langsmithrb).to receive(:configure).and_yield(Langsmithrb.config)
      expect(Langsmithrb.config).to receive(:tracing_enabled=).with(false)
      described_class.configure(api_key: "test_api_key", tracing: false)
    end
  end

  describe ".enabled?" do
    before do
      allow(Langsmithrb.config).to receive(:tracing_enabled).and_return(true)
      allow(Langsmithrb.config).to receive(:api_key).and_return("test_api_key")
    end

    it "returns true when tracing is enabled and api_key is present" do
      expect(described_class.enabled?).to be_truthy
    end

    it "returns false when tracing is disabled" do
      allow(Langsmithrb.config).to receive(:tracing_enabled).and_return(false)
      expect(described_class.enabled?).to be_falsey
    end

    it "returns false when api_key is not present" do
      allow(Langsmithrb.config).to receive(:api_key).and_return(nil)
      expect(described_class.enabled?).to be_falsey
    end
  end

  describe ".project_name" do
    it "returns the project name from Langsmithrb config" do
      allow(Langsmithrb.config).to receive(:project_name).and_return("test_project")
      expect(described_class.project_name).to eq("test_project")
    end
  end
end
