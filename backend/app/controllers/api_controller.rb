class ApiController < ApplicationController
  rescue_from StandardError, with: :handle_exception
  rescue_from ActionController::UnpermittedParameters, with: :handle_param_error

  before_action :authenticate_user!, unless: :public_action?
  before_action :set_pagination_defaults

  rescue_from AuthError, with: :handle_auth_error
  rescue_from ActiveRecord::RecordNotFound, with: :handle_not_found
  rescue_from ActionController::ParameterMissing, with: :handle_param_missing

  protected

  def current_user
    @current_user ||= User.find(current_user_id) if current_user_id
  end

  def current_user_id
    request.env["current_user_id"]
  end

  def authenticate_user!
    raise UnauthorizedError unless current_user_id
  end

  def public_action?
    action_name.in?([ "create", "show" ]) && controller_name.in?([ "users", "sessions" ])
  end

  def set_pagination_defaults
    @page = params[:page].to_i || 1
    @perpage = [ params[:per_page].to_i, 100 ].min || 20
  end

  def json_response(data, status = 200)
    render json: data, status: status
  end

  def error_response(message, status = 400)
    render json: { error: message }, status: status
  end

  private

  def handle_exception(exception)
    case exception
    when ActiveRecord::RecordNotFound
      render json: { error: "Resource not found", code: :not_found }, status: :not_found

    when ActiveRecord::RecordInvalid
      render json: {
        error: "Validation failed",
        details: exception.record.errors.messages
      }, status: :unprocessable_entity

    when Jwt::InvalidTokenError
      render json: { error: "Invalid token", code: :invalid_token }, status: :unauthorized

    else
      Rails.logger.error(
        error: exception.class.name,
        message: exception.message,
        backtrace: exception.backtrace.first(10)
      )
      render json: { error: "Internal server error" }, status: :internal_server_error
    end
  end

  def handle_param_error(exception)
    render json: {
      error: "Invalid parameters",
      details: exception.message
    }, status: 400
  end

  def handle_auth_error(exception)
    render json: {
      error: exception.message,
      code: exception.code
    }, status: exception.status
  end

  def handle_not_found
    error_response("Resource not found", 404)
  end

  def handle_param_missing(exception)
    error_response("Mssing parameter: #{exception.params}", 400)
  end
end
