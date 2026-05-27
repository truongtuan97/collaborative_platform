class AddMissingColumnsToMentions < ActiveRecord::Migration[8.1]
  def change
    add_reference :mentions, :comment, null: false, foreign_key: true
    add_reference :mentions, :mentioned_user, null: false, foreign_key: { to_table: :users }

    add_index :mentions, [ :comment_id, :mentioned_user_id ], unique: true
  end
end
