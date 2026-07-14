class HealthCheckJob < ApplicationJob
  RETENTION = 7.days

  queue_as :default

  def perform
    Source.enabled.find_each do |source|
      next if source.health_url.blank?

      result = HealthProbe.check(source.health_url)
      source.health_checks.create!(
        up: result.up,
        http_status: result.http_status,
        response_time_ms: result.response_time_ms,
        checked_at: Time.current
      )
    rescue StandardError => e
      Rails.logger.warn("HealthCheckJob #{source.slug}: #{e.class}: #{e.message}")
    end

    HealthCheck.where(checked_at: ...RETENTION.ago).delete_all
  end
end
