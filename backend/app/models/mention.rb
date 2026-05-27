class Mention < ApplicationRecord
  belongs_to :comment
  belongs_to :mentioned_user, class_name: "User"

  validates :mentioned_user_id, uniqueness: { scope: :comment_id }
end