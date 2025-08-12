# frozen_string_literal: true

# Migration for creating the chat_messages table
class CreateChatMessages < ActiveRecord::Migration[7.0]
  def change
    create_table :chat_messages do |t|
      t.text :content, null: false
      t.boolean :is_user, default: true
      t.string :metadata
      t.string :langsmith_run_id

      t.timestamps
    end
    
    add_index :chat_messages, :is_user
    add_index :chat_messages, :langsmith_run_id
    add_index :chat_messages, :created_at
  end
end
