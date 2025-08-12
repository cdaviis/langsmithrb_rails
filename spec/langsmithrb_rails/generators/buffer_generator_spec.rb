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

require_relative "../../../lib/generators/langsmithrb_rails/buffer/buffer_generator"

RSpec.describe LangsmithrbRails::Generators::BufferGenerator do
  let(:generator) { described_class.new }
  
  before do
    # Allow generator methods to be stubbed
    allow(generator).to receive(:template)
    allow(generator).to receive(:create_file)
    allow(generator).to receive(:append_to_file)
    allow(generator).to receive(:say)
    allow(generator).to receive(:say_status)
    allow(generator).to receive(:empty_directory)
  end
  
  describe "#create_migration" do
    it "creates the migration file" do
      allow(Time).to receive_message_chain(:now, :utc, :strftime).and_return("20250812000000")
      
      expect(generator).to receive(:template).with(
        "migration.rb", "db/migrate/20250812000000_create_langsmith_run_buffers.rb"
      )
      
      generator.create_migration
    end
  end
  
  describe "#create_model" do
    it "creates the model file" do
      expect(generator).to receive(:template).with(
        "langsmith_run_buffer.rb", "app/models/langsmith_run_buffer.rb"
      )
      
      generator.create_model
    end
  end
  
  describe "#create_job" do
    it "creates the job file" do
      expect(generator).to receive(:template).with(
        "flush_buffer_job.rb", "app/jobs/langsmith/flush_buffer_job.rb"
      )
      
      generator.create_job
    end
  end
  
  describe "#create_rake_task" do
    it "creates the rake task file" do
      expect(generator).to receive(:template).with(
        "langsmith.rake", "lib/tasks/langsmith.rake"
      )
      
      generator.create_rake_task
    end
  end
  
  describe "#update_config" do
    context "when initializer exists" do
      before do
        allow(File).to receive(:exist?).with("config/initializers/langsmith.rb").and_return(true)
      end
      
      context "when buffer config is not present" do
        before do
          allow(File).to receive(:read).with("config/initializers/langsmith.rb").and_return("# LangSmith config\n")
        end
        
        it "appends buffer config to the initializer" do
          expect(generator).to receive(:append_to_file).with("config/initializers/langsmith.rb", /use_buffer/)
          expect(generator).to receive(:say_status).with(:append, anything, :green)
          
          generator.update_config
        end
      end
      
      context "when buffer config is already present" do
        before do
          allow(File).to receive(:read).with("config/initializers/langsmith.rb").and_return("use_buffer: true\n")
        end
        
        it "skips appending buffer config" do
          expect(generator).not_to receive(:append_to_file)
          expect(generator).to receive(:say_status).with(:skip, anything, :yellow)
          
          generator.update_config
        end
      end
    end
    
    context "when initializer doesn't exist" do
      before do
        allow(File).to receive(:exist?).with("config/initializers/langsmith.rb").and_return(false)
      end
      
      it "creates a new initializer with buffer config" do
        expect(generator).to receive(:say_status).with(:error, anything, :red)
        expect(generator).to receive(:say_status).with(:create, anything, :green)
        expect(generator).to receive(:create_file).with("config/initializers/langsmith.rb")
        
        generator.update_config
      end
    end
  end
  
  describe "#create_directories" do
    it "creates the necessary directories" do
      expect(generator).to receive(:empty_directory).with("app/jobs/langsmith")
      
      generator.create_directories
    end
  end
  
  describe "#display_post_install_message" do
    it "displays post-install message" do
      expect(generator).to receive(:say).at_least(3).times
      
      generator.display_post_install_message
    end
  end
end
