# frozen_string_literal: true

module LangsmithrbRails
  module Generators
    # Generator for adding LangSmith tracing to Rails applications
    class TracingGenerator < Rails::Generators::Base
      source_root File.expand_path("templates", __dir__)
      
      desc "Adds LangSmith tracing to your Rails application"
      
      def create_middleware
        template "request_tracing.rb", "app/middleware/langsmithrb_rails/request_tracing.rb"
      end
      
      def create_service_concern
        template "langsmith_traced.rb", "app/services/concerns/langsmith_traced.rb"
      end
      
      def create_job_concern
        template "langsmith_traced_job.rb", "app/jobs/concerns/langsmith_traced_job.rb"
      end
      
      def update_application_config
        application_rb_path = "config/application.rb"
        
        if File.exist?(application_rb_path)
          middleware_line = "    config.middleware.use LangsmithrbRails::RequestTracing"
          
          # Check if middleware is already configured
          if File.read(application_rb_path).include?(middleware_line)
            say_status :skip, "Middleware already configured in application.rb", :yellow
          else
            # Find the class Application < Rails::Application line
            application_content = File.read(application_rb_path)
            
            if application_content =~ /class Application < Rails::Application/
              inject_into_file application_rb_path, after: "class Application < Rails::Application\n" do
                <<~RUBY
                  # Use LangSmith request tracing middleware
                  #{middleware_line}
                
                RUBY
              end
              
              say_status :insert, "Added middleware to application.rb", :green
            else
              say_status :error, "Could not find the Application class in application.rb", :red
            end
          end
        else
          say_status :error, "Could not find application.rb", :red
        end
      end
      
      def create_directories
        empty_directory "app/middleware/langsmithrb_rails"
        empty_directory "app/services/concerns"
        empty_directory "app/jobs/concerns"
      end
      
      def display_post_install_message
        say "\n"
        say "LangSmith tracing has been added to your Rails application! 🎉", :green
        say "\n"
        say "Usage:", :yellow
        say "  1. Use the LangsmithTraced concern in your services:", :yellow
        say "     include LangsmithTraced", :yellow
        say "     LangsmithTraced.trace(name: 'my_operation', type: 'llm') { ... }", :yellow
        say "  2. Use the LangsmithTracedJob concern in your jobs:", :yellow
        say "     include LangsmithTracedJob", :yellow
        say "\n"
        say "To add a local buffer for traces, run:", :yellow
        say "  bin/rails g langsmithrb_rails:buffer", :yellow
        say "\n"
      end
    end
  end
end
