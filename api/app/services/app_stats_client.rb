require "net/http"

# Fetches usage stats from an app backend implementing the contract
# in docs/app-stats-contract.md.
class AppStatsClient
  TIMEOUT_SECONDS = 10

  class Error < StandardError; end

  Result = Struct.new(:active_users, :registered_users, keyword_init: true)

  # registered_users is optional in the contract — nil when the backend
  # doesn't report it yet, so active_users keeps flowing regardless.
  def stats(url, token: nil)
    uri = URI.parse(url)
    headers = { "Accept" => "application/json" }
    headers["Authorization"] = "Bearer #{token}" if token.present?

    response = Net::HTTP.start(
      uri.host, uri.port,
      use_ssl: uri.scheme == "https",
      open_timeout: TIMEOUT_SECONDS,
      read_timeout: TIMEOUT_SECONDS
    ) { |http| http.request(Net::HTTP::Get.new(uri, headers)) }

    raise Error, "Stats endpoint responded with #{response.code}" unless response.code.to_i == 200

    payload = JSON.parse(response.body)
    registered = payload["registered_users"]

    Result.new(
      active_users: Integer(payload.fetch("active_users")),
      registered_users: registered.nil? ? nil : Integer(registered)
    )
  rescue KeyError, ArgumentError, TypeError, JSON::ParserError => e
    raise Error, "Malformed stats response: #{e.message}"
  end
end
