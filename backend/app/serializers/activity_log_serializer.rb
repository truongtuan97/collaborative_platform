class ActivityLogSerializer < ActiveModel::Serializer
  attributes :id, :action, :details, :created_at

  belongs_to :user, serializer: UserSerializer
end