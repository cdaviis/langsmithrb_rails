# frozen_string_literal: true

module LangsmithrbRails
  module Generators
    # Generator for adding a demo LLM application with LangSmith tracing
    class DemoGenerator < Rails::Generators::Base
      source_root File.expand_path("templates", __dir__)
      
      desc "Adds a demo LLM application with LangSmith tracing"
      
      class_option :provider, type: :string, default: "openai",
                   desc: "LLM provider to use (openai, anthropic, or mock)"
      
      def check_dependencies
        # Check if the required gems are installed
        unless options[:provider] == "mock"
          gem_name = options[:provider] == "anthropic" ? "anthropic" : "ruby-openai"
          
          begin
            require options[:provider] == "anthropic" ? "anthropic" : "openai"
          rescue LoadError
            say_status :error, "#{gem_name} gem is required for this generator", :red
            say "Please add the following to your Gemfile and run bundle install:", :yellow
            say "gem '#{gem_name}'", :yellow
            exit 1
          end
        end
      end
      
      def create_service
        template "llm_service.rb", "app/services/llm_service.rb"
      end
      
      def create_controller
        template "chat_controller.rb", "app/controllers/chat_controller.rb"
      end
      
      def create_views
        empty_directory "app/views/chat"
        template "index.html.erb", "app/views/chat/index.html.erb"
      end
      
      def create_model
        template "chat_message.rb", "app/models/chat_message.rb"
      end
      
      def create_migration
        migration_template "create_chat_messages.rb", "db/migrate/create_chat_messages.rb"
      end
      
      def update_routes
        route "resources :chat, only: [:index, :create]"
      end
      
      def create_javascript
        empty_directory "app/javascript/controllers"
        template "chat_controller.js", "app/javascript/controllers/chat_controller.js"
      end
      
      def display_post_install_message
        say "\n"
        say "LangSmith demo application has been added to your Rails application! 🎉", :green
        say "\n"
        say "This adds:", :yellow
        say "  1. LLM service with LangSmith tracing", :yellow
        say "  2. Chat controller and views", :yellow
        say "  3. Chat message model and migration", :yellow
        say "\n"
        say "To set up the demo:", :yellow
        say "  1. Run the migration: bin/rails db:migrate", :yellow
        say "  2. Configure your LLM provider API key in your environment", :yellow
        say "  3. Start your Rails server: bin/rails server", :yellow
        say "  4. Visit http://localhost:3000/chat", :yellow
        say "\n"
        say "For OpenAI, set OPENAI_API_KEY in your environment", :yellow
        say "For Anthropic, set ANTHROPIC_API_KEY in your environment", :yellow
        say "\n"
      end
    end
  end
end
