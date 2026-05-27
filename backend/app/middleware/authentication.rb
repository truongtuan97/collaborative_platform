class Authentication
  def initialize(app)
    @app = app
  end

  def call(env)
    token = extract_token(env)

    if token
      begin
        payload = Jwt.decode(token)
        env["current_user_id"] = payload["user_id"]
      rescue Jwt::InvalidTokenError
        # Token invalid - will be handled by controller
      end
    end

    @app.call(env)
  end

  private

  def extract_token(env)
    auth_header = env["HTTP_AUTHORIZATION"]
    return nil unless auth_header

    auth_header.split(" ").last if auth_header.start_with?("Bearer")
  end
end