# frozen_string_literal: true

require "spec_helper"

RSpec.describe "LangSmith initializer template" do
  let(:initializer_path) { "/Users/chrisdavis/personal/langsmith/langsmithrb_rails/lib/langsmithrb_rails/generators/langsmithrb_rails/templates/langsmith_initializer.rb" }
  let(:initializer_content) { File.read(initializer_path) }
  
  it "exists" do
    expect(File.exist?(initializer_path)).to be true
  end
  
  it "contains configuration for Langsmithrb" do
    expect(initializer_content).to include("Langsmithrb.configure do |config|")
    expect(initializer_content).to include('config.api_key = ENV["LANGSMITH_API_KEY"]')
    expect(initializer_content).to include('config.project_name = ENV["LANGSMITH_PROJECT"]')
    expect(initializer_content).to include('config.tracing_enabled = ENV["LANGSMITH_API_KEY"].present?')
  end
  
  it "contains configuration for LangsmithrbRails" do
    expect(initializer_content).to include("LangsmithrbRails.configure do |config|")
    expect(initializer_content).to include('config.enabled = ENV["LANGSMITH_API_KEY"].present?')
    expect(initializer_content).to include('config.api_key = ENV["LANGSMITH_API_KEY"]')
    expect(initializer_content).to include('config.project_name = ENV["LANGSMITH_PROJECT"]')
  end
end
