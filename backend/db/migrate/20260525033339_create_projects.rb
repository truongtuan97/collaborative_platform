class CreateProjects < ActiveRecord::Migration[8.1]
  def change
    create_table :projects do |t|
      t.references :workspace, null: false, foreign_key: true
      t.string :name, null: false
      t.string :slug, null: false
      t.text :description
      t.string :color
      t.integer :status, default: 0  # 0: active, 1: archived
      t.references :owner, foreign_key: { to_table: :users }, null: false

      t.timestamps
    end

    add_index :projects, [ :workspace_id, :slug ], unique: true
    add_index :projects, [ :workspace_id, :status ]
    # add_index :projects, :owner_id
  end
end
