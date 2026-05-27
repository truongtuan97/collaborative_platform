class CommentSerializer < ActiveModel::Serializer
  attributes :id, :content, :lock_version, :created_at, :updated_at

  belongs_to :user, serializer: UserSerializer

  attribute :mentioned_users do
    object.mentions.map { |m| UserSerializer.new(m.mentioned_user) }
  end

  attribute :is_edited do
    object.updated_at > object.created_at + 1.minute
  end
end
