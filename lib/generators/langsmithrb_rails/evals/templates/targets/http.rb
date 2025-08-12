# frozen_string_literal: true

require "net/http"
require "uri"
require "json"

module LangsmithrbRails
  module Evals
    module Targets
      # HTTP target for evaluating LLM responses via API calls
      class Http
        # Initialize the target
        # @param config [Hash] Configuration options
        def initialize(config = {})
          @url = config["url"] || ENV["LANGSMITH_EVAL_TARGET_URL"]
          @headers = config["headers"] || {}
          @method = (config["method"] || "post").downcase
          @timeout = config["timeout"] || 30
          
          # Add default headers
          @headers["Content-Type"] ||= "application/json"
          @headers["Accept"] ||= "application/json"
          
          # Add authorization if provided
          if config["api_key"]
            @headers["Authorization"] ||= "Bearer #{config["api_key"]}"
          end
        end
        
        # Run the target with the given input
        # @param input [Hash] Input data
        # @return [Hash] Response data
        def run(input)
          # Validate URL
          unless @url
            return { error: "No target URL specified" }
          end
          
          # Create URI
          uri = URI.parse(@url)
          
          # Create HTTP client
          http = Net::HTTP.new(uri.host, uri.port)
          http.use_ssl = uri.scheme == "https"
          http.open_timeout = @timeout
          http.read_timeout = @timeout
          
          # Create request
          request = create_request(uri, input)
          
          # Add headers
          @headers.each do |key, value|
            request[key] = value
          end
          
          # Send request
          response = http.request(request)
          
          # Parse response
          parse_response(response)
        rescue => e
          { error: e.message }
        end
        
        private
        
        # Create the HTTP request
        # @param uri [URI] Request URI
        # @param input [Hash] Input data
        # @return [Net::HTTPRequest] HTTP request
        def create_request(uri, input)
          case @method
          when "get"
            # For GET requests, add parameters to the URL
            query = URI.encode_www_form(input)
            uri.query = query
            Net::HTTP::Get.new(uri)
          when "post"
            # For POST requests, add parameters to the body
            request = Net::HTTP::Post.new(uri)
            request.body = JSON.generate(input)
            request
          when "put"
            # For PUT requests, add parameters to the body
            request = Net::HTTP::Put.new(uri)
            request.body = JSON.generate(input)
            request
          else
            # Default to POST
            request = Net::HTTP::Post.new(uri)
            request.body = JSON.generate(input)
            request
          end
        end
        
        # Parse the HTTP response
        # @param response [Net::HTTPResponse] HTTP response
        # @return [Hash] Parsed response
        def parse_response(response)
          if response.code.to_i >= 200 && response.code.to_i < 300
            # Successful response
            if response["Content-Type"]&.include?("application/json")
              # Parse JSON response
              JSON.parse(response.body)
            else
              # Return raw response
              { text: response.body }
            end
          else
            # Error response
            {
              error: "HTTP error #{response.code}",
              body: response.body
            }
          end
        end
      end
    end
  end
end
