class Organization < ApplicationRecord
  # Associations
  belongs_to :owner, class_name: "User"
  has_many :organization_members, dependent: :destroy
  has_many :members, through: :organization_members, source: :user
  has_many :workspaces, dependent: :destroy

  # Validations
  validates :name, presence: true, length: { minimum: 3, maximum: 100 }
  validates :slug, presence: true, uniqueness: true, format: { with: /\A[a-z0-9-]+\z/ }

  # Callbacks
  before_create :generate_slug

  private

  def generate_slug
    self.slug = name.downcase.gsub(/[^\w\s-]/, "").gsub(/\s+/, "-") unless slug.present?
  end
end
