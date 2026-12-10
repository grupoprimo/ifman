require "test_helper"

class LoginTest < RedisIntegrationTest
  test "health check answers without a session" do
    get "/up"
    assert_response :success
  end

  test "login page renders without a redis connection" do
    get "/"
    assert_response :success
    assert_select "form[action='/login']"
  end

  test "login connects to redis and opens the dashboard" do
    login
    assert_equal "/dashboard", path
    assert_select "span.badge", /#{Regexp.escape(REDIS_ADDRESS)}/
  end

  test "login with an unreachable redis goes back to the login page" do
    post "/login", params: { user: "127.0.0.1:1", password: "" }
    follow_redirect!
    follow_redirect!
    assert_equal "/", path
    assert_select ".alert", /Connection to redis failed/
  end

  test "logout clears the session" do
    login
    delete "/login"
    assert_redirected_to "/"

    get "/dashboard"
    assert_redirected_to "/"
  end

  test "login with password" do
    address = ENV["REDIS_TEST_AUTH_ADDRESS"]
    password = ENV["REDIS_TEST_AUTH_PASSWORD"]
    skip "set REDIS_TEST_AUTH_ADDRESS and REDIS_TEST_AUTH_PASSWORD" if address.blank? || password.blank?

    post "/login", params: { user: address, password: "wrong" }
    follow_redirect!
    follow_redirect!
    assert_select ".alert", /Connection to redis failed/

    post "/login", params: { user: address, password: password }
    follow_redirect!
    assert_response :success
    assert_equal "/dashboard", path
  end
end
