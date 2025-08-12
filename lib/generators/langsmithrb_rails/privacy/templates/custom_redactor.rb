# frozen_string_literal: true

module LangsmithrbRails
  # Custom redactor for PII in LangSmith traces
  class CustomRedactor
    # Initialize the redactor with configuration
    # @param config [Hash] Configuration options
    def initialize(config = {})
      @config = config || {}
      @base_redactor = LangsmithrbRails::Redactor.new(config)
    end
    
    # Redact PII from text
    # @param text [String] Text to redact
    # @return [String] Redacted text
    def redact(text)
      return text unless text.is_a?(String)
      
      # First apply the base redactor
      result = @base_redactor.redact(text)
      
      # Then apply custom patterns
      custom_patterns.each do |pattern_name, pattern|
        result = apply_pattern(result, pattern_name, pattern)
      end
      
      result
    end
    
    # Redact PII from a hash or array
    # @param data [Hash, Array] Data to redact
    # @return [Hash, Array] Redacted data
    def redact_data(data)
      case data
      when String
        redact(data)
      when Hash
        redact_hash(data)
      when Array
        redact_array(data)
      else
        data
      end
    end
    
    private
    
    # Redact PII from a hash
    # @param hash [Hash] Hash to redact
    # @return [Hash] Redacted hash
    def redact_hash(hash)
      result = {}
      
      hash.each do |key, value|
        # Skip redaction for allowlisted keys
        if allowlisted_key?(key.to_s)
          result[key] = value
        else
          result[key] = redact_data(value)
        end
      end
      
      result
    end
    
    # Redact PII from an array
    # @param array [Array] Array to redact
    # @return [Array] Redacted array
    def redact_array(array)
      array.map { |item| redact_data(item) }
    end
    
    # Check if a key is allowlisted
    # @param key [String] Key to check
    # @return [Boolean] Whether the key is allowlisted
    def allowlisted_key?(key)
      (@config[:allowlist_keys] || []).any? do |pattern|
        if pattern.is_a?(Regexp)
          key =~ pattern
        else
          key == pattern.to_s
        end
      end
    end
    
    # Apply a redaction pattern
    # @param text [String] Text to redact
    # @param pattern_name [Symbol] Pattern name
    # @param pattern [Regexp, Hash] Pattern to apply
    # @return [String] Redacted text
    def apply_pattern(text, pattern_name, pattern)
      # Skip if the pattern is disabled
      return text if @config[:disabled_patterns]&.include?(pattern_name.to_s)
      
      if pattern.is_a?(Regexp)
        # Simple regex replacement
        text.gsub(pattern, "[REDACTED:#{pattern_name.upcase}]")
      elsif pattern.is_a?(Hash) && pattern[:pattern].is_a?(Regexp)
        # Advanced pattern with custom replacement
        replacement = pattern[:replacement] || "[REDACTED:#{pattern_name.upcase}]"
        text.gsub(pattern[:pattern], replacement)
      else
        # Invalid pattern
        text
      end
    end
    
    # Custom redaction patterns
    # @return [Hash] Custom patterns
    def custom_patterns
      {
        # Example: Redact API keys
        api_key: /\b(?:api[_-]?key|access[_-]?token)[=:]\s*["']?([a-zA-Z0-9]{20,})/i,
        
        # Example: Redact database connection strings
        db_connection: {
          pattern: /(?:postgres|mysql|mongodb):\/\/[^\s"']+/i,
          replacement: "[REDACTED:DATABASE_URL]"
        },
        
        # Example: Redact JWT tokens
        jwt: /eyJ[a-zA-Z0-9_-]+\.[a-zA-Z0-9_-]+\.[a-zA-Z0-9_-]+/,
        
        # Example: Redact session IDs
        session_id: /\b(?:session_id|sid)=([a-zA-Z0-9]{16,})/i,
        
        # Add your own custom patterns here
        # custom_pattern: /pattern/
      }
    end
  end
end
