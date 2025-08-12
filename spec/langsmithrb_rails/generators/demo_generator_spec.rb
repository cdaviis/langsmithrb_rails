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

require_relative "../../../lib/generators/langsmithrb_rails/demo/demo_generator"

RSpec.describe LangsmithrbRails::Generators::DemoGenerator do
  let(:generator) { described_class.new }
  
  before do
    # Allow generator methods to be stubbed
    allow(generator).to receive(:template)
    allow(generator).to receive(:create_file)
    allow(generator).to receive(:empty_directory)
    allow(generator).to receive(:say)
    allow(generator).to receive(:say_status)
    allow(generator).to receive(:route)
    allow(generator).to receive(:generate)
  end
  
  describe "#create_controller" do
    it "creates the chat controller file" do
      expect(generator).to receive(:template).with(
        "chat_controller.rb", "app/controllers/chat_controller.rb"
      )
      
      generator.create_controller
    end
  end
  
  describe "#create_model" do
    it "creates the chat message model file" do
      expect(generator).to receive(:template).with(
        "chat_message.rb", "app/models/chat_message.rb"
      )
      
      generator.create_model
    end
  end
  
  describe "#create_migration" do
    it "generates the migration" do
      expect(generator).to receive(:migration_template).with(
        "create_chat_messages.rb", "db/migrate/create_chat_messages.rb"
      )
      
      generator.create_migration
    end
  end
  
  describe "#create_views" do
    it "creates the view files" do
      expect(generator).to receive(:empty_directory).with("app/views/chat")
      expect(generator).to receive(:template).with(
        "index.html.erb", "app/views/chat/index.html.erb"
      )
      
      generator.create_views
    end
  end
  
  describe "#create_service" do
    it "creates the LLM service file" do
      expect(generator).to receive(:template).with(
        "llm_service.rb", "app/services/llm_service.rb"
      )
      
      generator.create_service
    end
  end
  
  describe "#create_javascript" do
    it "creates the JavaScript controller file" do
      expect(generator).to receive(:template).with(
        "chat_controller.js", "app/javascript/controllers/chat_controller.js"
      )
      
      generator.create_javascript
    end
  end
  
  describe "#update_routes" do
    it "adds routes to the routes file" do
      expect(generator).to receive(:route).with("resources :chat, only: [:index, :create]")
      
      generator.update_routes
    end
  end
  
  describe "#create_javascript" do
    it "creates the JavaScript controller file" do
      expect(generator).to receive(:empty_directory).with("app/javascript/controllers")
      expect(generator).to receive(:template).with(
        "chat_controller.js", "app/javascript/controllers/chat_controller.js"
      )
      
      generator.create_javascript
    end
  end
  
  describe "#display_post_install_message" do
    it "displays post-install message" do
      expect(generator).to receive(:say).at_least(3).times
      
      generator.display_post_install_message
    end
  end
end
