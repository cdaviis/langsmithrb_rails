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

require_relative "../../../lib/generators/langsmithrb_rails/tracing/tracing_generator"

RSpec.describe LangsmithrbRails::Generators::TracingGenerator do
  let(:generator) { described_class.new }
  
  before do
    # Allow generator methods to be stubbed
    allow(generator).to receive(:template)
    allow(generator).to receive(:create_file)
    allow(generator).to receive(:append_to_file)
    allow(generator).to receive(:say)
    allow(generator).to receive(:say_status)
    allow(generator).to receive(:empty_directory)
    allow(generator).to receive(:inject_into_file)
  end
  
  describe "#create_middleware" do
    it "creates the middleware file" do
      expect(generator).to receive(:template).with(
        "request_tracing.rb", "app/middleware/langsmithrb_rails/request_tracing.rb"
      )
      
      generator.create_middleware
    end
  end
  
  describe "#create_service_concern" do
    it "creates the service concern file" do
      expect(generator).to receive(:template).with(
        "langsmith_traced.rb", "app/services/concerns/langsmith_traced.rb"
      )
      
      generator.create_service_concern
    end
  end
  
  describe "#create_job_concern" do
    it "creates the job concern file" do
      expect(generator).to receive(:template).with(
        "langsmith_traced_job.rb", "app/jobs/concerns/langsmith_traced_job.rb"
      )
      
      generator.create_job_concern
    end
  end
  
  describe "#update_application_config" do
    context "when application.rb exists" do
      before do
        allow(File).to receive(:exist?).with("config/application.rb").and_return(true)
      end
      
      context "when middleware is not configured" do
        before do
          allow(File).to receive(:read).with("config/application.rb").and_return(
            "class Application < Rails::Application\n  # Config\nend"
          )
        end
        
        it "injects middleware configuration" do
          expect(generator).to receive(:inject_into_file).with(
            "config/application.rb", 
            {after: "class Application < Rails::Application\n"}
          ).and_yield
          expect(generator).to receive(:say_status).with(:insert, anything, :green)
          
          generator.update_application_config
        end
      end
      
      context "when middleware is already configured" do
        before do
          allow(File).to receive(:read).with("config/application.rb").and_return(
            "class Application < Rails::Application\n    config.middleware.use LangsmithrbRails::RequestTracing\nend"
          )
        end
        
        it "skips middleware configuration" do
          expect(generator).not_to receive(:inject_into_file)
          expect(generator).to receive(:say_status).with(:skip, anything, :yellow)
          
          generator.update_application_config
        end
      end
      
      context "when Application class is not found" do
        before do
          allow(File).to receive(:read).with("config/application.rb").and_return("# No Application class")
        end
        
        it "reports an error" do
          expect(generator).not_to receive(:inject_into_file)
          expect(generator).to receive(:say_status).with(:error, anything, :red)
          
          generator.update_application_config
        end
      end
    end
    
    context "when application.rb doesn't exist" do
      before do
        allow(File).to receive(:exist?).with("config/application.rb").and_return(false)
      end
      
      it "reports an error" do
        expect(generator).not_to receive(:inject_into_file)
        expect(generator).to receive(:say_status).with(:error, anything, :red)
        
        generator.update_application_config
      end
    end
  end
  
  describe "#create_directories" do
    it "creates the necessary directories" do
      expect(generator).to receive(:empty_directory).with("app/middleware/langsmithrb_rails")
      expect(generator).to receive(:empty_directory).with("app/services/concerns")
      expect(generator).to receive(:empty_directory).with("app/jobs/concerns")
      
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
