# frozen_string_literal: true

require "spec_helper"
require "fileutils"

# Mock Rails::Generators::Base if not already defined
unless defined?(Rails::Generators::Base)
  module Rails
    module Generators
      class Base
        def self.source_root(path = nil)
          @_source_root = path if path
          @_source_root
        end
        
        def self.desc(description)
          @_description = description
        end
      end
    end
  end
end

require_relative "../../../lib/generators/langsmithrb_rails/ci/ci_generator"

RSpec.describe LangsmithrbRails::Generators::CiGenerator do
  let(:generator) { described_class.new }
  
  before do
    # Allow generator methods to be stubbed
    allow(generator).to receive(:template)
    allow(generator).to receive(:create_file)
    allow(generator).to receive(:empty_directory)
    allow(generator).to receive(:say)
    allow(generator).to receive(:say_status)
  end
  
  describe "#create_github_workflow" do
    it "creates the GitHub workflow file" do
      expect(generator).to receive(:empty_directory).with(".github/workflows")
      expect(generator).to receive(:template).with(
        "langsmith-evals.yml", ".github/workflows/langsmith-evals.yml"
      )
      
      generator.create_github_workflow
    end
  end
  
  describe "#create_ci_script" do
    it "creates the CI script file" do
      expect(generator).to receive(:empty_directory).with("script/ci")
      expect(generator).to receive(:template).with(
        "langsmith_export_summary.rb", "script/ci/langsmith_export_summary.rb"
      )
      expect(generator).to receive(:chmod).with("script/ci/langsmith_export_summary.rb", 0755)
      
      generator.create_ci_script
    end
  end
  
  describe "#display_post_install_message" do
    it "displays post-install message" do
      expect(generator).to receive(:say).at_least(3).times
      
      generator.display_post_install_message
    end
  end
end
