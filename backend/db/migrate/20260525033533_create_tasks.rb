class CreateTasks < ActiveRecord::Migration[8.1]
  def change
    create_table :tasks do |t|
      t.references :project, null: false, foreign_key: true
      t.references :created_by, foreign_key: { to_table: :users }, null: false
      t.string :title, null: false
      t.text :description
      t.integer :status, default: 0  # 0: todo, 1: in_progress, 2: done
      t.integer :priority, default: 1  # 0: low, 1: medium, 2: high, 3: urgent
      t.datetime :due_date
      t.integer :lock_version, default: 0  # For optimistic locking

      t.timestamps
    end

    add_index :tasks, [ :project_id, :status ]
    add_index :tasks, [ :project_id, :priority ]
    add_index :tasks, :due_date
    add_index :tasks, :created_at
  end
end
