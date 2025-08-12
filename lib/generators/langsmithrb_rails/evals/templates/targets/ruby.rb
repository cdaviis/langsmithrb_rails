# frozen_string_literal: true

module LangsmithrbRails
  module Evals
    module Targets
      # Ruby target for evaluating LLM responses via direct Ruby calls
      class Ruby
        # Initialize the target
        # @param config [Hash] Configuration options
        def initialize(config = {})
          @class_name = config["class"]
          @method_name = config["method"]
          @args = config["args"] || []
          @kwargs = config["kwargs"] || {}
        end
        
        # Run the target with the given input
        # @param input [Hash] Input data
        # @return [Hash] Response data
        def run(input)
          # Validate configuration
          unless @class_name && @method_name
            return { error: "Class and method must be specified" }
          end
          
          # Find the class
          klass = find_class(@class_name)
          unless klass
            return { error: "Class #{@class_name} not found" }
          end
          
          # Check if the method exists
          unless klass.respond_to?(@method_name) || klass.instance_methods.include?(@method_name.to_sym)
            return { error: "Method #{@method_name} not found in #{@class_name}" }
          end
          
          # Prepare arguments
          args = prepare_args(input)
          kwargs = prepare_kwargs(input)
          
          # Call the method
          result = call_method(klass, args, kwargs)
          
          # Format the result
          format_result(result)
        rescue => e
          { error: e.message, backtrace: e.backtrace&.first(5) }
        end
        
        private
        
        # Find the class by name
        # @param class_name [String] Class name
        # @return [Class, nil] Class or nil if not found
        def find_class(class_name)
          class_name.split("::").inject(Object) do |mod, class_name|
            mod.const_get(class_name)
          end
        rescue NameError
          nil
        end
        
        # Prepare arguments for the method call
        # @param input [Hash] Input data
        # @return [Array] Arguments for the method call
        def prepare_args(input)
          @args.map do |arg|
            if arg.is_a?(String) && arg.start_with?("$")
              # Replace placeholders with input values
              key = arg[1..-1]
              input[key] || input[key.to_sym]
            else
              arg
            end
          end
        end
        
        # Prepare keyword arguments for the method call
        # @param input [Hash] Input data
        # @return [Hash] Keyword arguments for the method call
        def prepare_kwargs(input)
          result = {}
          
          @kwargs.each do |key, value|
            if value.is_a?(String) && value.start_with?("$")
              # Replace placeholders with input values
              input_key = value[1..-1]
              result[key.to_sym] = input[input_key] || input[input_key.to_sym]
            else
              result[key.to_sym] = value
            end
          end
          
          # Add all input values as keyword arguments if not already present
          input.each do |key, value|
            key_sym = key.to_sym
            result[key_sym] = value unless result.key?(key_sym)
          end
          
          result
        end
        
        # Call the method
        # @param klass [Class] Class to call the method on
        # @param args [Array] Arguments for the method call
        # @param kwargs [Hash] Keyword arguments for the method call
        # @return [Object] Result of the method call
        def call_method(klass, args, kwargs)
          if klass.respond_to?(@method_name)
            # Call class method
            klass.send(@method_name, *args, **kwargs)
          else
            # Call instance method
            klass.new.send(@method_name, *args, **kwargs)
          end
        end
        
        # Format the result
        # @param result [Object] Result of the method call
        # @return [Hash] Formatted result
        def format_result(result)
          case result
          when Hash
            result
          when String
            { text: result }
          when Array
            { items: result }
          else
            { output: result }
          end
        end
      end
    end
  end
end
