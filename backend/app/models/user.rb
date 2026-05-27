class User < ApplicationRecord
  # Security
  has_secure_password

  # Associations
  has_many :organization_members, dependent: :destroy
  has_many :organizations, through: :organization_members
  has_many :workspace_members, dependent: :destroy
  has_many :workspaces, through: :workspace_members
  has_many :task_assignments, dependent: :destroy
  has_many :tasks, through: :task_assignments
  has_many :created_tasks, class_name: "Task", foreign_key: "created_by_id"
  has_many :comments, dependent: :destroy

  # Validations
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, presence: true, length: { minimum: 8 }, if: :password_required?
  validates :first_name, :last_name, length: { maximum: 100 }, allow_blank: true

  enum :status, { active: 0, inactive: 1, suspended: 2 }

  # Scopes
  scope :active, -> { where(status: :active) }
  scope :by_email, ->(email) { where("LOWER(email) = LOWER(?)", email) }

  # Generate JWT token
  def generate_jwt
    payload = { user_id: id, exp: 24.hours.from_now.to_i }
    JWT.encode(payload, Rails.application.secrets.jwt_secret_key)
  end

  def password_required?
    password_digest.blank? || password.present?
  end
end
