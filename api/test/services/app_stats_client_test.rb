require "test_helper"

class AppStatsClientTest < ActiveSupport::TestCase
  test "reads active and registered users and sends the bearer token" do
    stub_request(:get, "https://app.example.com/internal/stats")
      .with(headers: { "Authorization" => "Bearer t0ken" })
      .to_return(status: 200, body: { active_users: 12, registered_users: 40 }.to_json)

    result = AppStatsClient.new.stats("https://app.example.com/internal/stats", token: "t0ken")

    assert_equal 12, result.active_users
    assert_equal 40, result.registered_users
  end

  test "registered_users is nil when the backend does not report it" do
    stub_request(:get, "https://app.example.com/internal/stats")
      .to_return(status: 200, body: { active_users: 12 }.to_json)

    result = AppStatsClient.new.stats("https://app.example.com/internal/stats")

    assert_equal 12, result.active_users
    assert_nil result.registered_users
  end

  test "raises on a non-200 response" do
    stub_request(:get, "https://app.example.com/internal/stats").to_return(status: 401)

    assert_raises(AppStatsClient::Error) do
      AppStatsClient.new.stats("https://app.example.com/internal/stats")
    end
  end

  test "raises on a malformed body" do
    stub_request(:get, "https://app.example.com/internal/stats")
      .to_return(status: 200, body: "{}")

    assert_raises(AppStatsClient::Error) do
      AppStatsClient.new.stats("https://app.example.com/internal/stats")
    end
  end

  test "raises on a non-numeric registered_users" do
    stub_request(:get, "https://app.example.com/internal/stats")
      .to_return(status: 200, body: { active_users: 12, registered_users: "lots" }.to_json)

    assert_raises(AppStatsClient::Error) do
      AppStatsClient.new.stats("https://app.example.com/internal/stats")
    end
  end
end
