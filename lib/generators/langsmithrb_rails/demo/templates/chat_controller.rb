# frozen_string_literal: true

# Controller for the chat demo
class ChatController < ApplicationController
  include LangsmithrbRails::TracedController
  
  # GET /chat
  def index
    @messages = ChatMessage.order(created_at: :asc).last(10)
    @message = ChatMessage.new
  end
  
  # POST /chat
  def create
    # Create trace for the entire request
    langsmith_trace("chat_request", run_type: "chain") do |run|
      @message = ChatMessage.new(message_params)
      @message.is_user = true
      
      if @message.save
        # Record the user message in the trace
        run.inputs = { user_message: @message.content }
        
        # Generate a response
        llm_service = LlmService.new
        context = ChatMessage.order(created_at: :asc).last(5).map do |msg|
          { is_user: msg.is_user, content: msg.content }
        end
        
        response = llm_service.generate(@message.content, context)
        
        # Create the assistant message
        @assistant_message = ChatMessage.create!(
          content: response,
          is_user: false
        )
        
        # Record the assistant response in the trace
        run.outputs = { assistant_message: @assistant_message.content }
        
        # Respond with both messages for AJAX updates
        render json: {
          user_message: render_to_string(partial: "message", locals: { message: @message }),
          assistant_message: render_to_string(partial: "message", locals: { message: @assistant_message })
        }
      else
        render json: { error: @message.errors.full_messages.join(", ") }, status: :unprocessable_entity
      end
    end
  end
  
  private
  
  # Only allow a list of trusted parameters through
  def message_params
    params.require(:chat_message).permit(:content)
  end
end
