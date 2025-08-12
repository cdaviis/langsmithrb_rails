# frozen_string_literal: true

module LangsmithrbRails
  module Generators
    # Generator for adding LangSmith buffer to Rails applications
    class BufferGenerator < Rails::Generators::Base
      source_root File.expand_path("templates", __dir__)
      
      desc "Adds LangSmith buffer to your Rails application"
      
      def create_migration
        timestamp = Time.now.utc.strftime("%Y%m%d%H%M%S")
        template "migration.rb", "db/migrate/#{timestamp}_create_langsmith_run_buffers.rb"
      end
      
      def create_model
        template "langsmith_run_buffer.rb", "app/models/langsmith_run_buffer.rb"
      end
      
      def create_job
        template "flush_buffer_job.rb", "app/jobs/langsmith/flush_buffer_job.rb"
      end
      
      def create_rake_task
        template "langsmith.rake", "lib/tasks/langsmith.rake"
      end
      
      def update_config
        initializer_path = "config/initializers/langsmith.rb"
        
        if File.exist?(initializer_path)
          buffer_config = "\n# Enable buffer for LangSmith traces\nLangsmithrbRails::Config.set(:use_buffer, true)\n"
          
          # Check if buffer config is already present
          if File.read(initializer_path).include?("use_buffer")
            say_status :skip, "Buffer config already present in initializer", :yellow
          else
            append_to_file initializer_path, buffer_config
            say_status :append, "Added buffer config to initializer", :green
          end
        else
          say_status :error, "Could not find langsmith initializer", :red
          say_status :create, "Creating initializer with buffer config", :green
          
          create_file initializer_path do
            <<~RUBY
              # frozen_string_literal: true
              
              # LangSmith Rails Initializer
              
              # Configure LangSmith Rails
              LangsmithrbRails.configure do |config|
                # Whether LangSmith tracing is enabled
                config.enabled = ENV["LANGSMITH_API_KEY"].present?
                
                # LangSmith API key
                config.api_key = ENV["LANGSMITH_API_KEY"]
                
                # LangSmith project name
                config.project_name = ENV["LANGSMITH_PROJECT"]
              end
              
              # Enable buffer for LangSmith traces
              LangsmithrbRails::Config.set(:use_buffer, true)
            RUBY
          end
        end
      end
      
      def create_directories
        empty_directory "app/jobs/langsmith"
      end
      
      def display_post_install_message
        say "\n"
        say "LangSmith buffer has been added to your Rails application! 🎉", :green
        say "\n"
        say "Next steps:", :yellow
        say "  1. Run the migration to create the buffer table:", :yellow
        say "     bin/rails db:migrate", :yellow
        say "  2. Set up a job to flush the buffer periodically:", :yellow
        say "     # In config/sidekiq.yml or equivalent", :yellow
        say "     :schedule:", :yellow
        say "       langsmith_flush_buffer:", :yellow
        say "         cron: '*/5 * * * *'  # Every 5 minutes", :yellow
        say "         class: LangsmithFlushBufferJob", :yellow
        say "\n"
        say "You can also flush the buffer manually:", :yellow
        say "  bin/rails langsmith:flush", :yellow
        say "\n"
      end
    end
  end
end
