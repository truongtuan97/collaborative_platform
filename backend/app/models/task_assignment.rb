class TaskAssignment < ApplicationRecord
  belongs_to :task
  belongs_to :user
  belongs_to :assigned_by, class_name: "User", optional: true

  validates :user_id, uniqueness: { scope: :task_id }

  after_create :create_activity_log

  private

  def create_activity_log
    ActivityLog.create!(
      task: task,
      action: "assigned",
      user: assigned_by || task.created_by,
      details: { assigned_to: user.email }
    )
  end
end
