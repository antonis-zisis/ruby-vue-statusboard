# The four demo sources. Out of the box they point at the built-in mock
# services (MockController), so the dashboard lights up with zero config —
# the mock blog is deliberately flaky to demo the DOWN state. Point any of
# them at a real site or app backend via api/.env (see .env.example and
# docs/app-stats-contract.md), then re-run `bin/rails db:seed`.
mock_base = ENV["MOCK_BASE_URL"].presence || "http://localhost:3000"

[
  {
    slug: "website",
    name: "Website",
    kind: "website",
    adapter: "none",
    health_url: ENV["WEBSITE_URL"].presence || "#{mock_base}/mock/sites/website"
  },
  {
    slug: "blog",
    name: "Blog",
    kind: "blog",
    adapter: "none",
    health_url: ENV["BLOG_URL"].presence || "#{mock_base}/mock/sites/blog"
  },
  {
    slug: "app-one",
    name: "App One",
    kind: "app",
    adapter: "app_endpoint",
    health_url: ENV["APP_ONE_HEALTH_URL"].presence || "#{mock_base}/mock/apps/app-one/health",
    stats_url: ENV["APP_ONE_STATS_URL"].presence || "#{mock_base}/mock/apps/app-one/internal/stats"
  },
  {
    slug: "app-two",
    name: "App Two",
    kind: "app",
    adapter: "app_endpoint",
    health_url: ENV["APP_TWO_HEALTH_URL"].presence || "#{mock_base}/mock/apps/app-two/health",
    stats_url: ENV["APP_TWO_STATS_URL"].presence || "#{mock_base}/mock/apps/app-two/internal/stats"
  }
].each do |attrs|
  Source.find_or_initialize_by(slug: attrs[:slug]).update!(attrs)
end

puts "Seeded #{Source.count} sources."
