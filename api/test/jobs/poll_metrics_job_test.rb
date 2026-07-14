require "test_helper"

class PollMetricsJobTest < ActiveSupport::TestCase
  setup do
    @app_one_token_before = ENV["APP_ONE_STATS_TOKEN"]
  end

  teardown do
    ENV["APP_ONE_STATS_TOKEN"] = @app_one_token_before
  end

  test "snapshots active users from an app endpoint with its bearer token" do
    ENV["APP_ONE_STATS_TOKEN"] = "t0ken"
    source = Source.create!(
      name: "App One", slug: "app-one", kind: "app", adapter: "app_endpoint",
      stats_url: "https://api.app-one.test/internal/stats"
    )
    stub_request(:get, "https://api.app-one.test/internal/stats")
      .with(headers: { "Authorization" => "Bearer t0ken" })
      .to_return(status: 200, body: { active_users: 9 }.to_json)

    PollMetricsJob.perform_now

    assert_equal 9, source.metric_snapshots.sole.value
  end

  test "snapshots registered users alongside active users when reported" do
    source = Source.create!(
      name: "App One", slug: "app-one", kind: "app", adapter: "app_endpoint",
      stats_url: "https://api.app-one.test/internal/stats"
    )
    stub_request(:get, "https://api.app-one.test/internal/stats")
      .to_return(status: 200, body: { active_users: 9, registered_users: 40 }.to_json)

    PollMetricsJob.perform_now

    assert_equal 9, source.metric_snapshots.find_by(metric: "active_users").value
    assert_equal 40, source.metric_snapshots.find_by(metric: "registered_users").value
  end

  test "skips sources that are not configured yet" do
    source = Source.create!(name: "App Two", slug: "app-two", kind: "app", adapter: "app_endpoint")

    PollMetricsJob.perform_now

    assert_empty source.metric_snapshots
  end

  test "skips sources with no metrics adapter" do
    source = Source.create!(name: "Blog", slug: "blog", kind: "blog", adapter: "none")

    PollMetricsJob.perform_now

    assert_empty source.metric_snapshots
  end

  test "one failing source does not block the others" do
    failing = Source.create!(
      name: "App Two", slug: "app-two", kind: "app", adapter: "app_endpoint",
      stats_url: "https://api.app-two.test/internal/stats"
    )
    working = Source.create!(
      name: "App One", slug: "app-one", kind: "app", adapter: "app_endpoint",
      stats_url: "https://api.app-one.test/internal/stats"
    )
    stub_request(:get, "https://api.app-two.test/internal/stats").to_return(status: 500)
    stub_request(:get, "https://api.app-one.test/internal/stats")
      .to_return(status: 200, body: { active_users: 2 }.to_json)

    PollMetricsJob.perform_now

    assert_empty failing.metric_snapshots
    assert_equal 2, working.metric_snapshots.sole.value
  end

  test "prunes snapshots older than the retention window" do
    source = Source.create!(name: "App Two", slug: "app-two", kind: "app", adapter: "app_endpoint")
    old = source.metric_snapshots.create!(metric: "active_users", value: 1, captured_at: 91.days.ago)

    PollMetricsJob.perform_now

    assert_not MetricSnapshot.exists?(old.id)
  end
end
