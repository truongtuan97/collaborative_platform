class CreateOrganizations < ActiveRecord::Migration[8.1]
  def change
    create_table :organizations do |t|
      t.string :name, null: false
      t.string :slug, null: false
      t.text :description
      t.string :logo_url
      t.references :owner, foreign_key: { to_table: :users }, null: false

      t.timestamps
    end

    add_index :organizations, :slug, unique: true
    # add_index :organizations, :owner_id
    add_index :organizations, :created_at
  end
end
