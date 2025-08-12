# frozen_string_literal: true

module LangsmithrbRails
  module Generators
    # Generator for adding CI integration for LangSmith evaluations
    class CiGenerator < Rails::Generators::Base
      source_root File.expand_path("templates", __dir__)
      
      desc "Adds CI integration for LangSmith evaluations"
      
      def create_github_workflow
        empty_directory ".github/workflows"
        template "langsmith-evals.yml", ".github/workflows/langsmith-evals.yml"
      end
      
      def create_ci_script
        empty_directory "script/ci"
        template "langsmith_export_summary.rb", "script/ci/langsmith_export_summary.rb"
        chmod "script/ci/langsmith_export_summary.rb", 0755
      end
      
      def display_post_install_message
        say "\n"
        say "LangSmith CI integration has been added to your Rails application! 🎉", :green
        say "\n"
        say "This adds:", :yellow
        say "  1. GitHub Actions workflow for running evaluations", :yellow
        say "  2. Script for generating evaluation summaries for PR comments", :yellow
        say "\n"
        say "To customize the CI configuration:", :yellow
        say "  1. Edit .github/workflows/langsmith-evals.yml", :yellow
        say "  2. Configure the evaluation dataset and target in the workflow", :yellow
        say "\n"
      end
    end
  end
end
