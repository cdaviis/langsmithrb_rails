# frozen_string_literal: true

require "rails/generators"

module LangsmithrbRails
  module Generators
    # Generator for adding LangSmith support to a Rails application
    class LangsmithGenerator < Rails::Generators::Base
      source_root File.expand_path("templates", __dir__)
      desc "Adds LangSmith support to your Rails application"

      def create_initializer
        template "langsmith_initializer.rb", "config/initializers/langsmith.rb"
      end

      def update_env_example
        create_file ".env.example" unless File.exist?(".env.example")
        
        # Check if LangSmith config is already in the file
        env_content = File.exist?(".env.example") ? File.read(".env.example") : ""
        return if env_content.include?("LANGSMITH_API_KEY")
        
        append_to_file ".env.example" do
          # Add a newline if the file doesn't end with one
          (env_content.end_with?("\n") ? "" : "\n") + 
          <<~ENV
            # LangSmith configuration
            LANGSMITH_API_KEY=
            LANGSMITH_PROJECT=
          ENV
        end
      end

      def update_gitignore
        create_file ".gitignore" unless File.exist?(".gitignore")
        
        # Check if .env is already in gitignore
        gitignore_content = File.exist?(".gitignore") ? File.read(".gitignore") : ""
        return if gitignore_content.match?(/^\.env\s*$/)
        
        append_to_file ".gitignore" do
          # Add a newline if the file doesn't end with one
          (gitignore_content.end_with?("\n") ? "" : "\n") + 
          <<~GITIGNORE
            # LangSmith
            .env
          GITIGNORE
        end
      end

      def display_post_install_message
        say "\n🎉 LangSmith support has been added to your Rails application!", :green
        say "\nTo enable LangSmith tracing, add the following to your .env file:", :yellow
        say "LANGSMITH_API_KEY=your_api_key", :yellow
        say "LANGSMITH_PROJECT=your_project_name (optional)", :yellow
        say "\nYou can get your API key from https://smith.langchain.com/", :yellow
        say "\nRestart your Rails server to apply the changes.", :yellow
      end
    end
  end
end
