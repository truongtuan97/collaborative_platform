module AuthenticationHelper
  def auth_headers(user)
    token = Jwt.encode(user_id: user.id)
    { "Authorization": "Bearer #{token}" }
  end

  def user_headers(user)
    auth_headers(user)
  end
end
