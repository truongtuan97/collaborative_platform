class CreateWorkspaceMembers < ActiveRecord::Migration[8.1]
  def change
    create_table :workspace_members do |t|
      t.timestamps
    end
  end
end
