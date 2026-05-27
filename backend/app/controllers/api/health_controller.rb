module Api
  class HealthController < ApiController
    skip_before_action :authenticate_user!

    def check
      json_response({
        status: "ok",
        timestamp: Time.current,
        version: "1.0.0"
      })
    end
  end
end
