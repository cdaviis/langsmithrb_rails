# frozen_string_literal: true

# Model for buffering LangSmith traces
class LangsmithRunBuffer < ApplicationRecord
  # Validations
  validates :name, presence: true
  validates :run_type, presence: true
  validates :status, presence: true
  
  # Scopes
  scope :pending, -> { where(status: "pending") }
  scope :failed, -> { where(status: "failed") }
  scope :sent, -> { where(status: "sent") }
  scope :ready_to_retry, -> { where(status: "failed").where("retry_count < ?", 5) }
  
  # Send the trace to LangSmith
  # @return [Boolean] Whether the trace was sent successfully
  def send_to_langsmith
    client = LangsmithrbRails::Client.new
    
    if run_id.present?
      # This is an update operation
      response = client.update_run(run_id, payload)
    else
      # This is a create operation
      response = client.create_run(payload)
      
      # Store the run ID if available
      if response&.dig(:status) == 200 && response&.dig(:body, "id").present?
        update(run_id: response.dig(:body, "id"))
      end
    end
    
    if response&.dig(:status) == 200
      update(status: "sent")
      true
    else
      increment!(:retry_count)
      update(
        status: "failed", 
        error: response&.dig(:error) || "Unknown error"
      )
      false
    end
  rescue => e
    increment!(:retry_count)
    update(
      status: "failed", 
      error: e.message
    )
    false
  end
  
  # Mark the trace as failed
  # @param error [String] Error message
  # @return [Boolean] Whether the update was successful
  def mark_failed(error)
    increment!(:retry_count)
    update(
      status: "failed", 
      error: error
    )
  end
  
  # Mark the trace as sent
  # @return [Boolean] Whether the update was successful
  def mark_sent
    update(status: "sent")
  end
end
