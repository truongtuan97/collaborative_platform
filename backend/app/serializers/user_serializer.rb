class UserSerializer < ActiveModel::Serializer
  attributes :id, :email, :first_name, :last_name, :avatar_url, :status, :created_at, :last_login_at

  def status
    object.status
  end
end
