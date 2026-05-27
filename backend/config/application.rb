require_relative "boot"

require "rails"
require_relative "../app/middleware/authentication"
require_relative "../app/services/request_logger.rb"
# Pick the frameworks you want:
require "active_model/railtie"
require "active_job/railtie"
require "active_record/railtie"
require "active_storage/engine"
require "action_controller/railtie"
require "action_mailer/railtie"
require "action_mailbox/engine"
require "action_text/engine"
require "action_view/railtie"
require "action_cable/engine"
# require "rails/test_unit/railtie"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module CollaborativePlatform
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 8.1

    # Please, add to the `ignore` list any other `lib` subdirectories that do
    # not contain `.rb` files, or that should not be reloaded or eager loaded.
    # Common ones are `templates`, `generators`, or `middleware`, for example.
    config.autoload_lib(ignore: %w[assets tasks])

    config.api_only = true

    config.middleware.insert_before 0, Rack::Cors do
      allow do
        origins "localhost:3000", "localhost:3001"
        resource "*", headers: :any, methods: [ :get, :post, :put, :patch, :delete ]
      end
    end

    config.middleware.use Authentication
    config.middleware.use RequestLogger

    config.time_zone = "UTC"
    config.i18n.default_locale = :en

    # Logging
    config.log_formatter = ::Logger::Formatter.new
    config.logger = ActiveSupport::TaggedLogging.new(ActiveSupport::Logger.new(STDOUT))
  end
end
