class AddMissingColumnsToWorkspaceMembers < ActiveRecord::Migration[8.1]
  def change
    add_reference :workspace_members, :workspace, null: false, foreign_key: true
    add_reference :workspace_members, :user, null: false, foreign_key: true
    add_column :workspace_members, :role, :integer, default: 2  # 0: owner, 1: admin, 2: member, 3: guest

    add_index :workspace_members, [ :workspace_id, :user_id ], unique: true
  end
end
