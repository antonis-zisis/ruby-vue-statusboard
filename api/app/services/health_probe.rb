require "net/http"

# Performs a single HTTP health check against a URL.
# Any 2xx counts as up; timeouts and connection errors count as down.
class HealthProbe
  TIMEOUT_SECONDS = 5

  Result = Struct.new(:up, :http_status, :response_time_ms, keyword_init: true)

  def self.check(url)
    uri = URI.parse(url)
    started = Process.clock_gettime(Process::CLOCK_MONOTONIC)

    response = Net::HTTP.start(
      uri.host, uri.port,
      use_ssl: uri.scheme == "https",
      open_timeout: TIMEOUT_SECONDS,
      read_timeout: TIMEOUT_SECONDS
    ) { |http| http.get(uri.request_uri) }

    elapsed_ms = ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - started) * 1000).round

    Result.new(
      up: response.code.to_i.between?(200, 299),
      http_status: response.code.to_i,
      response_time_ms: elapsed_ms
    )
  rescue StandardError
    Result.new(up: false, http_status: nil, response_time_ms: nil)
  end
end
