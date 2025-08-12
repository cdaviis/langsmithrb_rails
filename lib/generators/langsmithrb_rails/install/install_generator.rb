# frozen_string_literal: true

module LangsmithrbRails
  module Generators
    # Generator for installing LangSmith Rails integration
    class InstallGenerator < Rails::Generators::Base
      source_root File.expand_path("templates", __dir__)
      
      desc "Creates LangSmith configuration files for your Rails application"
      
      def create_initializer
        template "initializer.rb", "config/initializers/langsmith.rb"
      end
      
      def create_config_file
        template "config.yml", "config/langsmith.yml"
      end
      
      def display_post_install_message
        say "\n"
        say "LangSmith Rails has been installed! 🎉", :green
        say "\n"
        say "Next steps:", :yellow
        say "  1. Add your LangSmith API key to your environment:", :yellow
        say "     export LANGSMITH_API_KEY=your_api_key", :yellow
        say "  2. Optionally set your LangSmith project name:", :yellow
        say "     export LANGSMITH_PROJECT=your_project_name", :yellow
        say "\n"
        say "To enable tracing in your Rails app, run:", :yellow
        say "  bin/rails g langsmithrb_rails:tracing", :yellow
        say "\n"
      end
    end
  end
end
