# frozen_string_literal: true

# Configure LangSmith using the langsmithrb gem

# First, configure the langsmithrb gem directly
Langsmithrb.configure do |config|
  config.api_key = ENV["LANGSMITH_API_KEY"]
  config.project_name = ENV["LANGSMITH_PROJECT"]
  config.tracing_enabled = ENV["LANGSMITH_API_KEY"].present?
end

# Then, configure our Rails integration
LangsmithrbRails.configure do |config|
  # Enable LangSmith tracing
  config.enabled = ENV["LANGSMITH_API_KEY"].present?
  
  # Your LangSmith API key from https://smith.langchain.com/
  config.api_key = ENV["LANGSMITH_API_KEY"]
  
  # Optional: The project name to use for LangSmith traces
  config.project_name = ENV["LANGSMITH_PROJECT"]
end
