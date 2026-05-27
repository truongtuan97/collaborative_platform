class AddCommentCountToTask < ActiveRecord::Migration[8.1]
  def change
    add_column :tasks, :comments_count, :integer, default: 0, null: false
  end
end
