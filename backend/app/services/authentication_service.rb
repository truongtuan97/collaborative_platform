class AuthenticationService
  def initialize(email, password)
    @email = email
    @password = password
  end

  def authenticate
    user = User.by_email(@email).first

    if user&.authenticate(@password) && user.active?
      update_login_timestamp(user)
      { user: user, token: generate_token(user) }
    else
      raise InvalidCredentailsError
    end
  end

  private

  def generate_token(user)
    Jwt.encode(user_id: user.id)
  end

  def update_login_timestamp(user)
    user.update(last_login_at: Time.current)
  end
end
