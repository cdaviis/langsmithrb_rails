# frozen_string_literal: true

# Model for storing chat messages
class ChatMessage < ApplicationRecord
  # Validations
  validates :content, presence: true
  
  # Scopes
  scope :user_messages, -> { where(is_user: true) }
  scope :assistant_messages, -> { where(is_user: false) }
  scope :recent, -> { order(created_at: :desc) }
  
  # Get the conversation history as an array of messages
  # @param limit [Integer] Maximum number of messages to return
  # @return [Array<Hash>] Array of messages with role and content
  def self.conversation_history(limit = 10)
    recent.limit(limit).map do |message|
      {
        role: message.is_user? ? "user" : "assistant",
        content: message.content
      }
    end.reverse
  end
end
