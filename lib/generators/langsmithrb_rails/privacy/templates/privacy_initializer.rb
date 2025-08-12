# frozen_string_literal: true

# Load custom redactor
require_relative "../../app/lib/langsmithrb_rails/custom_redactor"

# Load privacy configuration
privacy_config_path = Rails.root.join("config/langsmith_privacy.yml")
privacy_config = if File.exist?(privacy_config_path)
                   YAML.load_file(privacy_config_path)[Rails.env] || {}
                 else
                   {}
                 end

# Convert string keys to symbols
privacy_config = privacy_config.transform_keys(&:to_sym)

# Convert allowlist patterns to regex if they use wildcard syntax
if privacy_config[:allowlist_keys].is_a?(Array)
  privacy_config[:allowlist_keys] = privacy_config[:allowlist_keys].map do |pattern|
    if pattern.is_a?(String) && pattern.include?("*")
      # Convert glob pattern to regex
      Regexp.new("^#{Regexp.escape(pattern).gsub("\\*", ".*")}$")
    else
      pattern
    end
  end
end

# Initialize the custom redactor
LangsmithrbRails.configure do |config|
  # Use the custom redactor for PII redaction
  config.redactor = LangsmithrbRails::CustomRedactor.new(privacy_config)
  
  # Configure privacy-related settings
  config.redact_pii = privacy_config[:redact_pii] != false
  
  # Optionally configure specific fields to redact
  if privacy_config[:redact_fields].is_a?(Array)
    config.redact_fields = privacy_config[:redact_fields]
  end
end
