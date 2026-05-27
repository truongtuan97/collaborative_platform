class WorkspaceMember < ApplicationRecord
  belongs_to :workspace
  belongs_to :user

  enum :role, { owner: 0, admin: 1, member: 2, guest: 3 }

  validates :user_id, uniqueness: { scope: :workspace_id }
end
