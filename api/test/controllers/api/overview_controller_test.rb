require "test_helper"

module Api
  class OverviewControllerTest < ActionDispatch::IntegrationTest
    setup do
      @app_one = Source.create!(name: "App One", slug: "app-one", kind: "app", adapter: "app_endpoint")
      @app_one.health_checks.create!(up: true, http_status: 200, response_time_ms: 42, checked_at: Time.current)
      @app_one.metric_snapshots.create!(metric: "active_users", value: 12, captured_at: 10.minutes.ago)
      @app_one.metric_snapshots.create!(metric: "active_users", value: 15, captured_at: Time.current)
      @app_one.metric_snapshots.create!(metric: "registered_users", value: 40, captured_at: Time.current)

      @blog = Source.create!(name: "Blog", slug: "blog", kind: "blog", adapter: "none")
    end

    test "returns every enabled source with health, latest metric, and history" do
      get "/api/overview"

      assert_response :success
      body = response.parsed_body
      assert_equal %w[app-one blog], body["sources"].map { |s| s["slug"] }

      app_one = body["sources"].first
      assert app_one.dig("health", "up")
      assert_equal 42, app_one.dig("health", "response_time_ms")
      assert app_one["active_users_tracked"]
      assert_equal 15.0, app_one.dig("active_users", "value")
      assert_equal 40.0, app_one.dig("registered_users", "value")
      assert_equal [ 12.0, 15.0 ], app_one["history"].map { |p| p["value"] }
    end

    test "sources without readings return null health and metrics" do
      get "/api/overview"

      blog = response.parsed_body["sources"].last
      assert_nil blog["health"]
      assert_nil blog["active_users"]
      assert_nil blog["registered_users"]
      assert_equal [], blog["history"]
    end

    test "sources with no metrics adapter report active_users_tracked as false" do
      get "/api/overview"

      blog = response.parsed_body["sources"].last
      assert_equal false, blog["active_users_tracked"]
    end

    test "excludes disabled sources" do
      Source.create!(name: "Old", slug: "old", kind: "app", adapter: "app_endpoint", enabled: false)

      get "/api/overview"

      assert_not response.parsed_body["sources"].any? { |s| s["slug"] == "old" }
    end
  end
end
