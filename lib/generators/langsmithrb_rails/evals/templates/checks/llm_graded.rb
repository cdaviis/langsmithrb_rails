# frozen_string_literal: true

module LangsmithrbRails
  module Evals
    module Checks
      # LLM-based grading for evaluating responses
      class LlmGraded
        # Check if the response is correct using an LLM
        # @param input [Hash] Input data
        # @param response [Hash] Response data
        # @param expected [Hash] Expected output data
        # @return [Hash] Evaluation result
        def self.evaluate(input, response, expected)
          result = {
            score: 0.0,
            reasoning: "",
            passed: false
          }
          
          # Extract the answer from the response
          answer = extract_answer(response)
          expected_answer = extract_answer(expected)
          
          # Create the prompt for the LLM
          prompt = create_grading_prompt(input, answer, expected_answer)
          
          # Call the LLM for grading
          llm_response = call_llm(prompt)
          
          # Parse the LLM response
          parsed_result = parse_llm_response(llm_response)
          
          # Update the result with the parsed data
          result[:score] = parsed_result[:score]
          result[:reasoning] = parsed_result[:reasoning]
          result[:passed] = parsed_result[:score] >= 0.7
          
          result
        end
        
        # Extract the answer from the response
        # @param response [Hash] Response data
        # @return [String] Extracted answer
        def self.extract_answer(response)
          return response["answer"] if response["answer"]
          return response["text"] if response["text"]
          return response["content"] if response["content"]
          return response["output"] if response["output"]
          return response.to_s
        end
        
        # Create a prompt for the LLM to grade the response
        # @param input [Hash] Input data
        # @param answer [String] Actual answer
        # @param expected_answer [String] Expected answer
        # @return [String] Prompt for the LLM
        def self.create_grading_prompt(input, answer, expected_answer)
          <<~PROMPT
            You are an expert evaluator. Your task is to grade the quality and correctness of a response.
            
            Question: #{input["question"]}
            
            Expected Answer: #{expected_answer}
            
            Actual Response: #{answer}
            
            Please evaluate the response based on:
            1. Correctness: Is the information accurate?
            2. Completeness: Does it fully address the question?
            3. Clarity: Is it well-explained and easy to understand?
            
            Provide your evaluation in the following format:
            
            Score: [a number between 0.0 and 1.0]
            Reasoning: [your detailed explanation]
          PROMPT
        end
        
        # Call the LLM for grading
        # @param prompt [String] Prompt for the LLM
        # @return [String] LLM response
        def self.call_llm(prompt)
          # Check if OpenAI is configured
          if defined?(OpenAI) && ENV["OPENAI_API_KEY"].present?
            client = OpenAI::Client.new(access_token: ENV["OPENAI_API_KEY"])
            response = client.chat(
              parameters: {
                model: ENV.fetch("LANGSMITH_EVAL_MODEL", "gpt-3.5-turbo"),
                messages: [{ role: "user", content: prompt }],
                temperature: 0.0
              }
            )
            return response.dig("choices", 0, "message", "content")
          end
          
          # Check if Anthropic is configured
          if defined?(Anthropic) && ENV["ANTHROPIC_API_KEY"].present?
            client = Anthropic::Client.new(api_key: ENV["ANTHROPIC_API_KEY"])
            response = client.messages.create(
              model: ENV.fetch("LANGSMITH_EVAL_MODEL", "claude-2"),
              max_tokens: 1024,
              messages: [{ role: "user", content: prompt }]
            )
            return response.content.first.text
          end
          
          # Fall back to a simple evaluation
          "Score: 0.5\nReasoning: Unable to perform LLM-based evaluation. Please configure an LLM provider."
        end
        
        # Parse the LLM response
        # @param response [String] LLM response
        # @return [Hash] Parsed result
        def self.parse_llm_response(response)
          result = {
            score: 0.5,
            reasoning: "Unable to parse LLM response"
          }
          
          # Extract score
          if response =~ /Score:\s*([\d\.]+)/i
            result[:score] = $1.to_f
            # Ensure score is between 0 and 1
            result[:score] = [0.0, [1.0, result[:score]].min].max
          end
          
          # Extract reasoning
          if response =~ /Reasoning:\s*(.+)/im
            result[:reasoning] = $1.strip
          end
          
          result
        end
      end
    end
  end
end
