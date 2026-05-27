module Api
  class SessionsController < ApiController
    skip_before_action :authenticate_user!, only: [ :create ]

    # POST /api/sessions
    # Login endpoint
    def create
      result = AuthenticationService.new(
        params.require(:email),
        params.require(:password)
      ).authenticate

      json_response({
        user: UserSerializer.new(result[:user]),
        token: result[:token]
      }, 201)
    end

    # DELETE /api/sessions/:id
    # Logout endpoint (token invalidation handled on frontend)
    def destroy
      # Optional: add token to blacklist or invalidate
      head :no_content
    end
  end
end
