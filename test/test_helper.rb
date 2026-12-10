ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

# Integration tests run against a real Redis, addressed the same way as in the login
# form (host:port, optionally /db). Every test flushes that database, so never point
# REDIS_TEST_ADDRESS to a Redis that holds real feature flags.
class RedisIntegrationTest < ActionDispatch::IntegrationTest
  REDIS_ADDRESS = ENV.fetch("REDIS_TEST_ADDRESS", "localhost:6379/15")

  setup do
    @redis = Redis.new(url: "redis://#{REDIS_ADDRESS}")
    @redis.flushdb
  end

  teardown do
    @redis.flushdb
    @redis.close
  end

  private

  def login
    post "/login", params: { user: REDIS_ADDRESS, password: "" }
    follow_redirect!
    assert_response :success
  end

  # Keys read by the services through Kurtain.
  def percentage_key(feature)
    "feature:#{feature}:percentage"
  end

  def users_key(feature)
    "feature:#{feature}:users"
  end
end
