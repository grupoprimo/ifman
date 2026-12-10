require "active_support/core_ext/integer/time"

Rails.application.configure do
  # Settings specified here will take precedence over those in config/application.rb.

  # There is no key in the repository: production only boots with SECRET_KEY_BASE in the
  # environment. SECRET_KEY_BASE_DUMMY is only for `assets:precompile` during the image build.
  if ENV["SECRET_KEY_BASE"].blank? && ENV["SECRET_KEY_BASE_DUMMY"].blank?
    raise "SECRET_KEY_BASE is not set. Generate one with `openssl rand -hex 64`."
  end

  # Code is not reloaded between requests.
  config.enable_reloading = false

  # Eager load code on boot for better performance and memory savings (ignored by Rake tasks).
  config.eager_load = true

  # Full error reports are disabled.
  config.consider_all_requests_local = false

  # Turn on fragment caching in view templates.
  config.action_controller.perform_caching = true

  # Cache assets for far-future expiry since they are all digest stamped.
  config.public_file_server.headers = { "cache-control" => "public, max-age=#{1.year.to_i}" }

  # TLS is controlled by the environment because the app is reached over plain HTTP
  # (kubectl port-forward) as well as behind an ingress. Both are off unless set to "true".
  #
  # RAILS_ASSUME_SSL=true: a TLS-terminating proxy is in front, treat requests as HTTPS.
  config.assume_ssl = ENV["RAILS_ASSUME_SSL"] == "true"

  # RAILS_FORCE_SSL=true: redirect HTTP to HTTPS, send Strict-Transport-Security and use
  # secure cookies. Only enable it when every client reaches the app over HTTPS.
  config.force_ssl = ENV["RAILS_FORCE_SSL"] == "true"

  # Never redirect the health check, so probes keep working over plain HTTP.
  config.ssl_options = { redirect: { exclude: ->(request) { request.path == "/up" } } }

  # Log to STDOUT with the current request id as a default log tag.
  config.log_tags = [ :request_id ]
  config.logger   = ActiveSupport::TaggedLogging.logger(STDOUT)

  # Change to "debug" to log everything (including potentially personally-identifiable information!).
  config.log_level = ENV.fetch("RAILS_LOG_LEVEL", "info")

  # Prevent health checks from clogging up the logs.
  config.silence_healthcheck_path = "/up"

  # Don't log any deprecations.
  config.active_support.report_deprecations = false

  # Enable locale fallbacks for I18n (makes lookups for any locale fall back to
  # the I18n.default_locale when a translation cannot be found).
  config.i18n.fallbacks = true
end
