# frozen_string_literal: true

require "spec_helper"
require "fileutils"

# Mock Rails::Generators::Base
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

require_relative "../../../lib/langsmithrb_rails/generators/langsmithrb_rails/langsmith_generator"

RSpec.describe LangsmithrbRails::Generators::LangsmithGenerator do
  let(:generator) { described_class.new }
  
  before do
    # Allow generator methods to be stubbed
    allow(generator).to receive(:template)
    allow(generator).to receive(:create_file)
    allow(generator).to receive(:append_to_file)
    allow(generator).to receive(:say)
  end
  
  describe "#create_initializer" do
    it "creates the initializer file" do
      expect(generator).to receive(:template).with(
        "langsmith_initializer.rb", "config/initializers/langsmith.rb"
      )
      
      generator.create_initializer
    end
  end
  
  describe "#update_env_example" do
    context "when .env.example doesn't exist" do
      before do
        allow(File).to receive(:exist?).with(".env.example").and_return(false)
        expect(generator).to receive(:create_file).with(".env.example")
      end
      
      it "creates the file and appends LangSmith configuration" do
        expect(generator).to receive(:append_to_file).with(".env.example")
        generator.update_env_example
      end
    end
    
    context "when .env.example exists without LangSmith config" do
      before do
        allow(File).to receive(:exist?).with(".env.example").and_return(true)
        allow(File).to receive(:read).with(".env.example").and_return("EXISTING_VAR=value\n")
      end
      
      it "appends LangSmith configuration" do
        expect(generator).to receive(:append_to_file).with(".env.example")
        generator.update_env_example
      end
    end
    
    context "when .env.example already has LangSmith config" do
      before do
        allow(File).to receive(:exist?).with(".env.example").and_return(true)
        allow(File).to receive(:read).with(".env.example").and_return("LANGSMITH_API_KEY=test\n")
      end
      
      it "doesn't modify the file" do
        expect(generator).not_to receive(:append_to_file)
        generator.update_env_example
      end
    end
  end

  describe "#update_gitignore" do
    context "when .gitignore doesn't exist" do
      before do
        allow(File).to receive(:exist?).with(".gitignore").and_return(false)
        expect(generator).to receive(:create_file).with(".gitignore")
      end
      
      it "creates the file and appends .env" do
        expect(generator).to receive(:append_to_file).with(".gitignore")
        generator.update_gitignore
      end
    end
    
    context "when .gitignore exists without .env" do
      before do
        allow(File).to receive(:exist?).with(".gitignore").and_return(true)
        allow(File).to receive(:read).with(".gitignore").and_return("/node_modules\n")
      end
      
      it "appends .env to the file" do
        expect(generator).to receive(:append_to_file).with(".gitignore")
        generator.update_gitignore
      end
    end
    
    context "when .gitignore already has .env" do
      before do
        allow(File).to receive(:exist?).with(".gitignore").and_return(true)
        allow(File).to receive(:read).with(".gitignore").and_return(".env\n")
      end
      
      it "doesn't modify the file" do
        expect(generator).not_to receive(:append_to_file)
        generator.update_gitignore
      end
    end
  end

  describe "#display_post_install_message" do
    it "displays post-install message" do
      expect(generator).to receive(:say).at_least(1).times
      generator.display_post_install_message
    end
  end
end
