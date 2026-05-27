class Project < ApplicationRecord
  belongs_to :workspace
  belongs_to :owner, class_name: "User"
  has_many :tasks, dependent: :destroy

  enum :status, { active: 0, archived: 1 }

  validates :name, presence: true, length: { minimum: 3, maximum: 100 }
  validates :slug, presence: true, uniqueness: { scope: :workspace_id }

  scope :active, -> { where(status: :active) }
end
