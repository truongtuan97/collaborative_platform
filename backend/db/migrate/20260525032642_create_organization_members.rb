class CreateOrganizationMembers < ActiveRecord::Migration[8.1]
  def change
    create_table :organization_members do |t|
      t.references :organization, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.integer :role, default: 1  # 0: owner, 1: member, 2: guest
      t.datetime :invited_at
      t.datetime :joined_at

      t.timestamps
    end

    add_index :organization_members, [ :organization_id, :user_id ], unique: true
  end
end
