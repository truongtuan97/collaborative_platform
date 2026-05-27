# frozen_string_literal: true

module Jwt
    class << self
        def encode(payload)
            payload_with_exp = payload.merge(exp: Time.current.to_i + 24.hours, iat: Time.current.to_i)
            JWT.encode(payload_with_exp, secret_key, "HS256")
        end

        def decode(token)
            JWT.decode(token, secret_key, true, algorithm: "HS256").first
        rescue JWT::DecodeError => e
            raise Jwt::InvalidTokenError, e.message
        end

        private

        def secret_key
          Rails.application.credentials.jwt_secret_key
        end
    end
end

class Jwt::InvalidTokenError < StandardError; end
