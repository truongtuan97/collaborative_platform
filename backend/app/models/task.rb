class Task < ApplicationRecord
  belongs_to :project
  belongs_to :created_by, class_name: "User"
  has_many :task_assignments, dependent: :destroy
  has_many :assignees, through: :task_assignments, source: :user
  has_many :comments, dependent: :destroy
  has_many :activity_logs, dependent: :destroy

  enum :status, { todo: 0, in_progress: 1, done: 2 }
  enum :priority, { low: 0, medium: 1, high: 2, urgent: 3 }

  validates :title, presence: true, length: { minimum: 3, maximum: 200 }

  scope :by_status, ->(status) { where(status: status) }
  scope :by_priority, ->(priority) { where(priority: priority) }
  scope :due_soon, -> { where("due_date <= ?", 7.days.from_now) }

  after_update_commit :invalidate_cache

  # Optimistic locking
  def update_with_lock(attributes)
    update!(attributes)
  rescue ActiveRecord::StaleObjectError
    errors.add(:base, "This task was modified by another user. Please refresh and try again.")
    false
  end

  private

  def invalidate_cache
    CachingService.invalidate_task(self)
  end
end
