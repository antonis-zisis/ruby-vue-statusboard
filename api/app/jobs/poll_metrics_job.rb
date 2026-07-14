class PollMetricsJob < ApplicationJob
  RETENTION = 90.days

  queue_as :default

  def perform
    Source.enabled.find_each do |source|
      stats = fetch_stats(source)
      next if stats.nil?

      captured_at = Time.current
      source.metric_snapshots.create!(
        metric: MetricSnapshot::ACTIVE_USERS,
        value: stats.active_users,
        captured_at: captured_at
      )

      unless stats.registered_users.nil?
        source.metric_snapshots.create!(
          metric: MetricSnapshot::REGISTERED_USERS,
          value: stats.registered_users,
          captured_at: captured_at
        )
      end
    rescue StandardError => e
      Rails.logger.warn("PollMetricsJob #{source.slug}: #{e.class}: #{e.message}")
    end

    MetricSnapshot.where(captured_at: ...RETENTION.ago).delete_all
  end

  private

  # Returns nil when the source isn't configured for metrics yet —
  # the card then shows "no data yet" instead of erroring.
  def fetch_stats(source)
    case source.adapter
    when "app_endpoint"
      return nil if source.stats_url.blank?

      AppStatsClient.new.stats(source.stats_url, token: source.stats_token)
    end
  end
end
