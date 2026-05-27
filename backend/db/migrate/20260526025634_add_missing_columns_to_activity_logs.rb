class AddMissingColumnsToActivityLogs < ActiveRecord::Migration[8.1]
  def change
    add_reference :activity_logs, :task, null: false, foreign_key: true
    add_reference :activity_logs, :user, null: false, foreign_key: true
    add_column :activity_logs, :action, :integer, null: false
    add_column :activity_logs, :details, :jsonb, default: {}

    add_index :activity_logs, [ :task_id, :action ]
    add_index :activity_logs, :created_at
  end
end
