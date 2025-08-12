# frozen_string_literal: true

require "spec_helper"

RSpec.describe LangsmithrbRails do
  describe ".configure" do
    it "yields the config object" do
      expect { |b| described_class.configure(&b) }.to yield_with_args(LangsmithrbRails::Config)
    end

    it "stores the config" do
      described_class.configure do |config|
        config.enabled = true
        config.api_key = "test_api_key"
        config.project_name = "test_project"
      end

      expect(described_class.config.enabled).to be_truthy
      expect(described_class.config.api_key).to eq("test_api_key")
      expect(described_class.config.project_name).to eq("test_project")
    end
  end

  describe ".config" do
    it "returns a Config instance" do
      expect(described_class.config).to be_a(LangsmithrbRails::Config)
    end

    it "returns the same instance when called multiple times" do
      expect(described_class.config).to be(described_class.config)
    end
  end
end
