class TaskSerializer < ActiveModel::Serializer
  attributes :id, :title, :description, :status, :priority, :due_date,
             :lock_version, :created_at, :updated_at

  has_many :assignees, serializer: UserSerializer
  has_many :comments, serializer: CommentSerializer
  has_many :activity_logs, serializer: ActivityLogSerializer

  belongs_to :project, serializer: ProjectSerializer

  attribute :created_by do
    UserSerializer.new(object.created_by)
  end

  attribute :comment_count do
    object.comments_count
  end
end
