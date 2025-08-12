# frozen_string_literal: true

module LangsmithrbRails
  module Generators
    # Generator for adding privacy features to Rails applications
    class PrivacyGenerator < Rails::Generators::Base
      source_root File.expand_path("templates", __dir__)
      
      desc "Adds privacy features for LangSmith traces"
      
      def create_custom_redactor
        template "custom_redactor.rb", "app/lib/langsmithrb_rails/custom_redactor.rb"
      end
      
      def create_initializer
        template "privacy_initializer.rb", "config/initializers/langsmith_privacy.rb"
      end
      
      def create_config_file
        template "privacy.yml", "config/langsmith_privacy.yml"
      end
      
      def display_post_install_message
        say "\n"
        say "LangSmith privacy features have been added to your Rails application! 🎉", :green
        say "\n"
        say "This adds:", :yellow
        say "  1. Custom redactor for PII in app/lib/langsmithrb_rails/custom_redactor.rb", :yellow
        say "  2. Privacy initializer in config/initializers/langsmith_privacy.rb", :yellow
        say "  3. Privacy configuration in config/langsmith_privacy.yml", :yellow
        say "\n"
        say "To customize redaction:", :yellow
        say "  1. Edit config/langsmith_privacy.yml to configure allowlists and patterns", :yellow
        say "  2. Modify app/lib/langsmithrb_rails/custom_redactor.rb to add custom patterns", :yellow
        say "\n"
      end
    end
  end
end
