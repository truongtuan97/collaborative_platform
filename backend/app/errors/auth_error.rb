class AuthError < StandardError
  attr_reader :status, :code

  def initialize(message, status = 401, code = nil)
    super(message)
    @status = status
    @code = code
  end
end

class InvalidCredentailsError < AuthError
  def initialize
    super("Invalid email or password", 401, :invalid_credentials)
  end
end

class  UnauthorizedError < AuthError
  def initialize
    super("Unauthorized access", 401, :unauthorized)
  end
end

class ForbiddenError < AuthError
  def initialize
    super("Forbidden", 403, :forbidden)
  end
end