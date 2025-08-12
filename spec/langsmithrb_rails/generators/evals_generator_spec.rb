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

require_relative "../../../lib/generators/langsmithrb_rails/evals/evals_generator"

RSpec.describe LangsmithrbRails::Generators::EvalsGenerator do
  let(:generator) { described_class.new }
  
  before do
    # Allow generator methods to be stubbed
    allow(generator).to receive(:template)
    allow(generator).to receive(:create_file)
    allow(generator).to receive(:empty_directory)
    allow(generator).to receive(:say)
    allow(generator).to receive(:say_status)
  end
  
  describe "#create_directories" do
    it "creates the necessary directories" do
      expect(generator).to receive(:empty_directory).with("config/langsmith/evals/datasets")
      expect(generator).to receive(:empty_directory).with("config/langsmith/evals/checks")
      expect(generator).to receive(:empty_directory).with("config/langsmith/evals/targets")
      
      generator.create_directories
    end
  end
  
  describe "#create_sample_dataset" do
    it "creates the sample dataset file" do
      expect(generator).to receive(:template).with(
        "datasets/sample.yml", "config/langsmith/evals/datasets/sample.yml"
      )
      
      generator.create_sample_dataset
    end
  end
  
  describe "#create_sample_check" do
    it "creates the check files" do
      expect(generator).to receive(:template).with(
        "checks/correctness.rb", "config/langsmith/evals/checks/correctness.rb"
      )
      expect(generator).to receive(:template).with(
        "checks/llm_graded.rb", "config/langsmith/evals/checks/llm_graded.rb"
      )
      
      generator.create_sample_check
    end
  end
  
  describe "#create_sample_target" do
    it "creates the target files" do
      expect(generator).to receive(:template).with(
        "targets/http.rb", "config/langsmith/evals/targets/http.rb"
      )
      expect(generator).to receive(:template).with(
        "targets/ruby.rb", "config/langsmith/evals/targets/ruby.rb"
      )
      
      generator.create_sample_target
    end
  end
  
  describe "#create_rake_task" do
    it "creates the rake task file" do
      expect(generator).to receive(:template).with(
        "langsmith_evals.rake", "lib/tasks/langsmith_evals.rake"
      )
      
      generator.create_rake_task
    end
  end
  
  describe "#display_post_install_message" do
    it "displays post-install message" do
      expect(generator).to receive(:say).at_least(3).times
      
      generator.display_post_install_message
    end
  end
end
