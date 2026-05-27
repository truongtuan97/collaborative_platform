class CreateTaskAssignments < ActiveRecord::Migration[8.1]
  def change
    create_table :task_assignments do |t|
      t.references :task, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.references :assigned_by, foreign_key: { to_table: :users }
      t.datetime :assigned_at

      t.timestamps
    end

    add_index :task_assignments, [ :task_id, :user_id ], unique: true
  end
end
