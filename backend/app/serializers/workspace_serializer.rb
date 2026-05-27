class WorkspaceSerializer < ActiveModel::Serializer
  attributes :id, :name, :slug, :description, :avatar_url, :created_at, :updated_at

  belongs_to :organization, serializer: OrganizationSerializer
  has_many :members, serializer: UserSerializer

  attribute :owner do
    UserSerializer.new(object.owner)
  end

  attribute :member_count do
    object.members.count
  end
end
