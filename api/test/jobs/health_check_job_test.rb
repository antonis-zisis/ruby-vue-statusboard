require "test_helper"

class HealthCheckJobTest < ActiveSupport::TestCase
  setup do
    @source = Source.create!(
      name: "App One", slug: "app-one", kind: "app", adapter: "app_endpoint",
      health_url: "https://api.app-one.test/up"
    )
  end

  test "records an up check for a healthy source" do
    stub_request(:get, "https://api.app-one.test/up").to_return(status: 200)

    HealthCheckJob.perform_now

    check = @source.health_checks.sole
    assert check.up
    assert_equal 200, check.http_status
  end

  test "records a down check when the source fails" do
    stub_request(:get, "https://api.app-one.test/up").to_timeout

    HealthCheckJob.perform_now

    assert_not @source.health_checks.sole.up
  end

  test "skips sources without a health URL" do
    bare = Source.create!(name: "Blog", slug: "blog", kind: "blog", adapter: "none")
    stub_request(:get, "https://api.app-one.test/up").to_return(status: 200)

    HealthCheckJob.perform_now

    assert_empty bare.health_checks
  end

  test "skips disabled sources" do
    @source.update!(enabled: false)

    HealthCheckJob.perform_now

    assert_empty @source.health_checks
  end

  test "prunes checks older than the retention window" do
    stub_request(:get, "https://api.app-one.test/up").to_return(status: 200)
    old = @source.health_checks.create!(up: true, checked_at: 8.days.ago)

    HealthCheckJob.perform_now

    assert_not HealthCheck.exists?(old.id)
  end
end
