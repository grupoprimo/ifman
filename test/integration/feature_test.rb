require "test_helper"

class FeatureTest < RedisIntegrationTest
  setup { login }

  test "dashboard lists features already stored in redis" do
    @redis.set(percentage_key("checkout"), "25")
    @redis.sadd(users_key("checkout"), %w[1 2])
    @redis.sadd(users_key("only-users"), "3")

    get "/dashboard"
    assert_response :success
    assert_select "a.collection-item", text: "checkout", count: 1
    assert_select "a.collection-item", text: "only-users", count: 1
  end

  test "show reads the percentage and the users" do
    @redis.set(percentage_key("checkout"), "42")
    @redis.sadd(users_key("checkout"), %w[alice bob])

    get "/feature/checkout"
    assert_response :success
    assert_select "input#percentage[value='42']"
    assert_select ".chip .user", text: "alice"
    assert_select ".chip .user", text: "bob"
  end

  test "create writes the percentage as a string with zero" do
    post "/feature", params: { feature: "new-flag" }
    assert_redirected_to "/dashboard"

    assert_equal "string", @redis.type(percentage_key("new-flag"))
    assert_equal "0", @redis.get(percentage_key("new-flag"))
    assert_not @redis.exists?(users_key("new-flag"))
  end

  test "create rejects names with a colon" do
    post "/feature", params: { feature: "bad:name" }
    assert_redirected_to "/feature/new"
    assert_empty @redis.keys("*")
  end

  test "update percentage writes the new value as a string" do
    @redis.set(percentage_key("checkout"), "0")

    put "/feature/checkout", params: { percentage: "70" }, xhr: true
    assert_response :success
    assert_equal "location.reload();", response.body

    assert_equal "string", @redis.type(percentage_key("checkout"))
    assert_equal "70", @redis.get(percentage_key("checkout"))
  end

  test "add user writes a set and trims the names" do
    post "/feature/checkout", params: { user: "u1, u2 ,u3" }, xhr: true
    assert_response :success

    assert_equal "set", @redis.type(users_key("checkout"))
    assert_equal %w[u1 u2 u3], @redis.smembers(users_key("checkout")).sort
  end

  test "delete user removes only that member" do
    @redis.sadd(users_key("checkout"), %w[u1 u2 dave@example.com])

    delete "/feature/checkout/user/dave@example.com", as: :json
    assert_response :success
    assert_equal({ "user" => "dave@example.com" }, response.parsed_body)

    assert_equal %w[u1 u2], @redis.smembers(users_key("checkout")).sort
  end

  test "search user answers 200 for members and 404 otherwise" do
    @redis.sadd(users_key("checkout"), "u1")

    get "/feature/checkout/user/u1"
    assert_response :ok

    get "/feature/checkout/user/u9"
    assert_response :not_found
  end

  test "search user finds names with dots" do
    @redis.sadd(users_key("checkout"), %w[dave@example.com first.last])

    get "/feature/checkout/user/dave@example.com"
    assert_response :ok

    get "/feature/checkout/user/first.last"
    assert_response :ok
  end

  test "destroy removes both keys" do
    @redis.set(percentage_key("checkout"), "10")
    @redis.sadd(users_key("checkout"), "u1")

    delete "/feature/checkout", xhr: true
    assert_response :success

    assert_not @redis.exists?(percentage_key("checkout"))
    assert_not @redis.exists?(users_key("checkout"))
  end

  test "list, search and new pages render" do
    @redis.sadd(users_key("checkout"), "u1")

    get "/feature/checkout/list"
    assert_response :success
    assert_select ".chip .user", text: "u1"

    get "/feature/checkout/search"
    assert_response :success
    assert_select "input#search"

    get "/feature/new"
    assert_response :success
  end

  test "report returns every user" do
    users = (1..1_000).map { |i| "user-#{i}" }
    @redis.sadd(users_key("checkout"), users)

    get "/feature/checkout/report"
    assert_response :success
    assert_equal "application/text", response.media_type
    assert_equal users.sort, response.body.split.sort
  end

  test "only the keys read by Kurtain are written" do
    post "/feature", params: { feature: "flag" }
    put "/feature/flag", params: { percentage: "55" }, xhr: true
    post "/feature/flag", params: { user: "a,b" }, xhr: true
    delete "/feature/flag/user/a", as: :json

    assert_equal [ percentage_key("flag"), users_key("flag") ].sort, @redis.keys("*").sort
    assert_equal "55", @redis.get(percentage_key("flag"))
    assert_equal %w[b], @redis.smembers(users_key("flag"))
  end
end
