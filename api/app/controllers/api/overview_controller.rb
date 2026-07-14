module Api
  class OverviewController < ApplicationController
    def show
      render json: {
        generated_at: Time.current.iso8601,
        sources: Source.enabled.order(:id).map { |source| source_payload(source) }
      }
    end

    private

    def source_payload(source)
      health = source.latest_health_check
      latest = source.latest_metric(MetricSnapshot::ACTIVE_USERS)
      registered = source.latest_metric(MetricSnapshot::REGISTERED_USERS)

      {
        id: source.id,
        slug: source.slug,
        name: source.name,
        kind: source.kind,
        health: health && {
          up: health.up,
          http_status: health.http_status,
          response_time_ms: health.response_time_ms,
          checked_at: health.checked_at.iso8601
        },
        active_users_tracked: source.tracks_active_users?,
        active_users: latest && {
          value: latest.value.to_f,
          captured_at: latest.captured_at.iso8601
        },
        registered_users: registered && {
          value: registered.value.to_f,
          captured_at: registered.captured_at.iso8601
        },
        history: source.metric_history(MetricSnapshot::ACTIVE_USERS).map do |snapshot|
          { value: snapshot.value.to_f, captured_at: snapshot.captured_at.iso8601 }
        end
      }
    end
  end
end
