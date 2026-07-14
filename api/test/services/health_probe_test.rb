require "test_helper"

class HealthProbeTest < ActiveSupport::TestCase
  test "2xx counts as up with status and latency" do
    stub_request(:get, "https://example.com/up").to_return(status: 200)

    result = HealthProbe.check("https://example.com/up")

    assert result.up
    assert_equal 200, result.http_status
    assert result.response_time_ms >= 0
  end

  test "5xx counts as down but keeps the status" do
    stub_request(:get, "https://example.com/up").to_return(status: 503)

    result = HealthProbe.check("https://example.com/up")

    assert_not result.up
    assert_equal 503, result.http_status
  end

  test "timeouts count as down without a status" do
    stub_request(:get, "https://example.com/up").to_timeout

    result = HealthProbe.check("https://example.com/up")

    assert_not result.up
    assert_nil result.http_status
    assert_nil result.response_time_ms
  end

  test "invalid URLs count as down" do
    assert_not HealthProbe.check("not a url").up
  end
end
