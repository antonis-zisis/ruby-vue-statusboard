# Built-in fake upstream services so the dashboard has something to watch out
# of the box: two "sites" answering health probes (the blog is flaky on
# purpose, so the DOWN state shows up now and then) and two "app backends"
# implementing the stats contract in docs/app-stats-contract.md with
# plausible, slowly growing numbers. Point the seeds at real services via
# api/.env to replace them.
class MockController < ApplicationController
  BLOG_FLAKINESS = 0.15
  LAUNCH_DATE = Date.new(2026, 1, 1) # registered_users grows from here

  def site
    if params[:slug] == "blog" && rand < BLOG_FLAKINESS
      head :service_unavailable
    else
      render plain: "ok"
    end
  end

  def app_health
    render json: { status: "ok" }
  end

  # A real stats endpoint requires a bearer token (see the contract); the mock
  # skips auth so a fresh clone runs with zero configuration.
  def app_stats
    registered = registered_users

    render json: {
      active_users: active_users(registered),
      registered_users: registered
    }
  end

  private

  # A couple of signups a day since launch, offset per app so the cards differ.
  def registered_users
    days = [ (Date.current - LAUNCH_DATE).to_i, 0 ].max

    40 + params[:slug].to_s.sum % 60 + days * 2
  end

  # Roughly a quarter of the user base, following a gentle day/night curve
  # plus jitter so the sparkline has a shape.
  def active_users(registered)
    wave = Math.sin(Time.current.hour / 24.0 * 2 * Math::PI)

    [ (registered * 0.25 + wave * registered * 0.08 + rand(-2..2)).round, 0 ].max
  end
end
