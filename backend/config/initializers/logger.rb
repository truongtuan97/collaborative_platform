# Structured logging setup
if Rails.env.production?
  logger = ActiveSupport::Logger.new(STDOUT)
  logger.formatter = ::Logger::Formatter.new
  Rails.logger = ActiveSupport::TaggedLogging.new(logger)
end
