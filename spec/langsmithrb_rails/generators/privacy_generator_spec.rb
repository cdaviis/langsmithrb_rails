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

require_relative "../../../lib/generators/langsmithrb_rails/privacy/privacy_generator"

RSpec.describe LangsmithrbRails::Generators::PrivacyGenerator do
  let(:generator) { described_class.new }
  
  before do
    # Allow generator methods to be stubbed
    allow(generator).to receive(:template)
    allow(generator).to receive(:create_file)
    allow(generator).to receive(:empty_directory)
    allow(generator).to receive(:say)
    allow(generator).to receive(:say_status)
  end
  
  describe "#create_custom_redactor" do
    it "creates the custom redactor file" do
      expect(generator).to receive(:template).with(
        "custom_redactor.rb", "app/lib/langsmithrb_rails/custom_redactor.rb"
      )
      
      generator.create_custom_redactor
    end
  end
  
  describe "#create_initializer" do
    it "creates the privacy initializer file" do
      expect(generator).to receive(:template).with(
        "privacy_initializer.rb", "config/initializers/langsmith_privacy.rb"
      )
      
      generator.create_initializer
    end
  end
  
  describe "#create_config_file" do
    it "creates the privacy configuration file" do
      expect(generator).to receive(:template).with(
        "privacy.yml", "config/langsmith_privacy.yml"
      )
      
      generator.create_config_file
    end
  end
  
  describe "#display_post_install_message" do
    it "displays post-install message" do
      expect(generator).to receive(:say).at_least(3).times
      
      generator.display_post_install_message
    end
  end
end
