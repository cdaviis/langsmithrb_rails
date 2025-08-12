# frozen_string_literal: true

require "net/http"
require "json"
require "uri"

module LangsmithrbRails
  # Direct REST client for LangSmith API
  class Client
    # Initialize a new LangSmith client
    # @param api_key [String] LangSmith API key
    # @param api_url [String] LangSmith API URL
    def initialize(api_key: Config[:api_key], api_url: Config[:api_url])
      @api_key = api_key
      @api_url = api_url.chomp("/")
    end

    # Create a new run in LangSmith
    # @param payload [Hash] Run data
    # @return [Hash] Response with status and body
    def create_run(payload)
      post("/runs", payload)
    end

    # Update an existing run in LangSmith
    # @param id [String] Run ID
    # @param payload [Hash] Updated run data
    # @return [Hash] Response with status and body
    def update_run(id, payload)
      patch("/runs/#{id}", payload)
    end

    private

    # Make a POST request
    # @param path [String] API path
    # @param payload [Hash] Request payload
    # @return [Hash] Response with status and body
    def post(path, payload)
      request(Net::HTTP::Post, path, payload)
    end

    # Make a PATCH request
    # @param path [String] API path
    # @param payload [Hash] Request payload
    # @return [Hash] Response with status and body
    def patch(path, payload)
      request(Net::HTTP::Patch, path, payload)
    end

    # Make an HTTP request
    # @param klass [Class] Net::HTTP request class
    # @param path [String] API path
    # @param payload [Hash] Request payload
    # @return [Hash] Response with status and body
    def request(klass, path, payload)
      uri = URI.parse("#{@api_url}#{path}")
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = uri.scheme == "https"
      http.open_timeout = Config[:open_timeout_seconds]
      http.read_timeout = Config[:timeout_seconds]
      
      req = klass.new(uri.request_uri)
      req["Authorization"] = "Bearer #{@api_key}" if @api_key
      req["Content-Type"] = "application/json"
      req.body = JSON.generate(payload)
      
      res = http.request(req)
      { 
        status: res.code.to_i, 
        body: (JSON.parse(res.body) rescue { "raw" => res.body })
      }
    rescue => e
      { status: 0, error: e.message }
    end
  end
end
