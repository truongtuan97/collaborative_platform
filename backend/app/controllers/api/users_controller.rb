module Api
  class UsersController < ApiController
    skip_before_action :authenticate_user!, only: [ :create ]

    # POST /api/users
    # User registration
    def create
      @user = User.new(user_params)

      if @user.save
        # Auto-login after registration
        token = Jwt.encode(user_id: @user.id)

        json_response({
          user: UserSerializer.new(@user),
          token: token
        }, 201)
      else
        error_response(@user.errors.full_message.json(","), 422)
      end
    end

    # GET /api/users/:id
    def show
      @user = User.find(params[:id])
      json_response(UserSerializer.new(@user))
    end

    # PATCH /api/users/:id
    def update
      @user = current_user
      authorize_user(@user)

      if @user.update(user_update_params)
        json_response(UserSerializer.new(@user))
      else
        error_response(@user.errors.full_message.join(", "), 422)
      end
    end

    # GET /api/me
    # Get current user profile
    def current
      json_response(UserSerializer.new(current_user))
    end

    private

    def user_params
      params.require(:user).permit(:email, :password, :password_confirmation, :first_name, :last_name)
    end

    def user_update_params
      params.require(:user).permit(:first_name, :last_name, :avatar_url)
    end

    def authorize_user!(user)
      raise ForbiddenError unless current_user.id == user.id
    end
  end
end
