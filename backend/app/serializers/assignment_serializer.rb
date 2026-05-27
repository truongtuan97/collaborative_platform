class AssignmentSerializer < ActiveModel::Serializer
  attributes :id, :assigned_at, :created_at

  belongs_to :user, serializer: UserSerializer

  attribute :assigned_by do
    UserSerializer.new(object.assigned_by) if object.assigned_by
  end
end
