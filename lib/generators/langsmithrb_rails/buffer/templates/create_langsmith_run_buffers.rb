# frozen_string_literal: true

# Migration for creating the langsmith_run_buffers table
class CreateLangsmithRunBuffers < ActiveRecord::Migration[7.0]
  def change
    create_table :langsmith_run_buffers do |t|
      t.string :name, null: false
      t.string :run_type, null: false
      t.string :status, null: false, default: "pending"
      t.string :request_id
      t.string :user_ref
      t.string :run_id
      t.string :parent_run_id
      t.datetime :started_at
      t.datetime :ended_at
      t.json :meta, default: {}
      t.json :payload, null: false
      t.text :error
      t.integer :retry_count, default: 0

      t.timestamps
    end
    
    add_index :langsmith_run_buffers, :status
    add_index :langsmith_run_buffers, :run_id
    add_index :langsmith_run_buffers, :request_id
    add_index :langsmith_run_buffers, :retry_count
  end
end
