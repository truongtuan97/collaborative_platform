class RequestLogger
  def initialize(app)
    @app = app
  end

  def call(env)
    start_time = Time.now
    status, headers, body = @app.call(env)
    duration = ((Time.now - start_time) * 1000).round(2)

    log_request(env, status, duration)
    [ status, headers, body ]
  end

  private def log_request(env, status, duration)
    Rails.logger.info({
      timestamp: Time.current.iso8601,
      method: env["REQUEST_METHOD"],
      path: env["PATH_INFO"],
      status: status,
      duration_ms: duration,
      user_agent: env["HTTP_USER_AGENT"]
    }.to_json)
  end
end
