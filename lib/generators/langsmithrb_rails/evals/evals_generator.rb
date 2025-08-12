# frozen_string_literal: true

module LangsmithrbRails
  module Generators
    # Generator for adding LangSmith evaluations to Rails applications
    class EvalsGenerator < Rails::Generators::Base
      source_root File.expand_path("templates", __dir__)
      
      desc "Adds LangSmith evaluations to your Rails application"
      
      def create_directories
        empty_directory "config/langsmith/evals/datasets"
        empty_directory "config/langsmith/evals/checks"
        empty_directory "config/langsmith/evals/targets"
      end
      
      def create_sample_dataset
        template "datasets/sample.yml", "config/langsmith/evals/datasets/sample.yml"
      end
      
      def create_sample_check
        template "checks/correctness.rb", "config/langsmith/evals/checks/correctness.rb"
        template "checks/llm_graded.rb", "config/langsmith/evals/checks/llm_graded.rb"
      end
      
      def create_sample_target
        template "targets/http.rb", "config/langsmith/evals/targets/http.rb"
        template "targets/ruby.rb", "config/langsmith/evals/targets/ruby.rb"
      end
      
      def create_rake_task
        template "langsmith_evals.rake", "lib/tasks/langsmith_evals.rake"
      end
      
      def display_post_install_message
        say "\n"
        say "LangSmith evaluations have been added to your Rails application! 🎉", :green
        say "\n"
        say "Usage:", :yellow
        say "  1. Customize the sample dataset in config/langsmith/evals/datasets/", :yellow
        say "  2. Run an evaluation:", :yellow
        say "     bin/rails langsmith:eval[sample,http,my_experiment]", :yellow
        say "  3. Compare experiments:", :yellow
        say "     bin/rails langsmith:compare[exp_a,exp_b]", :yellow
        say "\n"
        say "To add CI integration for evaluations, run:", :yellow
        say "  bin/rails g langsmithrb_rails:ci", :yellow
        say "\n"
      end
    end
  end
end
