class ActivityLog < ApplicationRecord
  belongs_to :task
  belongs_to :user

  enum :action, { created: 0, updated: 1, assigned: 2, commented: 3, status_changed: 4 }

  validates :action, presence: true

  scope :recent, -> { order(created_at: :desc) }
  scope :for_task, ->(task) { where(task: task) }
end
