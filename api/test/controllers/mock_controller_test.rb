require "test_helper"

class MockControllerTest < ActionDispatch::IntegrationTest
  test "site responds ok" do
    get "/mock/sites/website"

    assert_response :success
  end

  test "flaky blog only ever answers 200 or 503" do
    statuses = 20.times.map do
      get "/mock/sites/blog"
      response.status
    end

    assert_empty statuses - [ 200, 503 ]
  end

  test "app health responds ok" do
    get "/mock/apps/app-one/health"

    assert_response :success
    assert_equal "ok", response.parsed_body["status"]
  end

  test "app stats returns plausible counts" do
    get "/mock/apps/app-one/internal/stats"

    assert_response :success
    body = response.parsed_body
    assert_operator body["active_users"], :>=, 0
    assert_operator body["registered_users"], :>, 0
    assert_operator body["active_users"], :<=, body["registered_users"]
  end

  test "different apps report different user bases" do
    get "/mock/apps/app-one/internal/stats"
    app_one = response.parsed_body["registered_users"]

    get "/mock/apps/app-two/internal/stats"
    app_two = response.parsed_body["registered_users"]

    assert_not_equal app_one, app_two
  end
end
