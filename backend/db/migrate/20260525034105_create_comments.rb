class CreateComments < ActiveRecord::Migration[8.1]
  def change
    create_table :comments do |t|
      t.references :task, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.text :content, null: false
      t.integer :lock_version, default: 0

      t.timestamps
    end

    # add_index :comments, :task_id
    # add_index :comments, :user_id
  end
end
