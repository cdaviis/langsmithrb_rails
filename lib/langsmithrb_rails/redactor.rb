# frozen_string_literal: true

module LangsmithrbRails
  # PII redaction utility for LangSmith traces
  class Redactor
    # Common PII patterns
    PATTERNS = {
      email: /\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Z|a-z]{2,}\b/,
      phone: /\b(\+\d{1,2}\s?)?\(?\d{3}\)?[\s.-]?\d{3}[\s.-]?\d{4}\b/,
      credit_card: /\b(?:\d{4}[-\s]?){3}\d{4}\b|\b\d{13,16}\b/,
      ssn: /\b\d{3}[-\s]?\d{2}[-\s]?\d{4}\b/,
      ip_address: /\b\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3}\b/
    }.freeze

    class << self
      # Allowlist of patterns that should not be redacted
      attr_accessor :allowlist

      # Custom patterns to redact beyond the defaults
      attr_accessor :custom_patterns

      # Initialize the class variables
      def setup
        @allowlist = []
        @custom_patterns = {}
      end

      # Scrub PII from the input
      # @param input [Object] Input to scrub (String, Hash, Array, etc.)
      # @return [Object] Redacted copy of the input
      def scrub(input)
        return input unless Config[:redact_by_default]
        
        case input
        when String
          scrub_string(input)
        when Hash
          input.transform_values { |v| scrub(v) }
        when Array
          input.map { |item| scrub(item) }
        else
          input
        end
      end

      private

      # Scrub PII from a string
      # @param text [String] String to scrub
      # @return [String] Redacted string
      def scrub_string(text)
        return text unless text.is_a?(String)
        
        result = text.dup
        
        # Skip redaction for allowlisted patterns
        return result if @allowlist&.any? { |pattern| text.match?(pattern) }
        
        # Apply default patterns
        PATTERNS.each do |type, pattern|
          result.gsub!(pattern) { |match| "[REDACTED #{type.upcase}]" }
        end
        
        # Apply custom patterns
        @custom_patterns&.each do |type, pattern|
          result.gsub!(pattern) { |match| "[REDACTED #{type.upcase}]" }
        end
        
        result
      end
    end
  end
end

# Initialize class variables
LangsmithrbRails::Redactor.setup
