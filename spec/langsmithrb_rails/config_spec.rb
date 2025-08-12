# frozen_string_literal: true

require "spec_helper"

RSpec.describe LangsmithrbRails::Config do
  let(:config) { described_class.new }

  describe "#initialize" do
    it "sets default values" do
      expect(config.enabled).to be_falsey
      expect(config.api_key).to be_nil
      expect(config.project_name).to be_nil
    end
  end

  describe "attribute accessors" do
    it "allows setting and getting enabled" do
      config.enabled = true
      expect(config.enabled).to be_truthy
    end

    it "allows setting and getting api_key" do
      config.api_key = "test_api_key"
      expect(config.api_key).to eq("test_api_key")
    end

    it "allows setting and getting project_name" do
      config.project_name = "test_project"
      expect(config.project_name).to eq("test_project")
    end
  end
end
