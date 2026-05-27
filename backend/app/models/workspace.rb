class Workspace < ApplicationRecord
  belongs_to :organization
  belongs_to :owner, class_name: "User"
  has_many :workspace_members, dependent: :destroy
  has_many :members, through: :workspace_members, source: :user
  has_many :projects, dependent: :destroy

  validates :name, presence: true, length: { minimum: 3, maximum: 100 }
  validates :slug, presence: true, uniqueness: { scope: :organization_id }
end
