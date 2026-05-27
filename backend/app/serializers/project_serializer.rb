class ProjectSerializer < ActiveModel::Serializer
  attributes :id, :name, :slug, :description, :color, :status, :created_at, :updated_at

  belongs_to :workspace, serializer: WorkspaceSerializer

  attribute :owner do
    UserSerializer.new(object.owner)
  end

  attribute :task_count do
    object.tasks.count
  end
end