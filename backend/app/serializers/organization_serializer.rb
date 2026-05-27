class OrganizationSerializer < ActiveModel::Serializer
  attributes :id, :name, :slug, :description, :logo_url, :created_at, :updated_at

  has_many :members, serializer: UserSerializer

  attribute :owner do
    UserSerializer.new(object.owner)
  end

  attribute :member_count do
    object.members.count
  end
end
