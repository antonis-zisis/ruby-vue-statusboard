class Source < ApplicationRecord
  KINDS = %w[app website blog].freeze
  ADAPTERS = %w[app_endpoint none].freeze

  has_many :health_checks, dependent: :destroy
  has_many :metric_snapshots, dependent: :destroy

  validates :name, presence: true
  validates :slug, presence: true, uniqueness: true
  validates :kind, inclusion: { in: KINDS }
  validates :adapter, inclusion: { in: ADAPTERS }

  scope :enabled, -> { where(enabled: true) }

  def latest_health_check
    health_checks.order(checked_at: :desc).first
  end

  def latest_metric(metric)
    metric_snapshots.where(metric:).order(captured_at: :desc).first
  end

  def metric_history(metric, limit: 24)
    metric_snapshots.where(metric:).order(captured_at: :desc).limit(limit).reverse
  end

  # False for sources with no metrics adapter configured (e.g. website/blog
  # until an analytics platform is chosen) — distinct from "configured but
  # no reading yet", which still tracks and just shows as pending.
  def tracks_active_users?
    adapter != "none"
  end

  # Per-source bearer token for the app stats endpoint, e.g. the
  # "app-one" source reads APP_ONE_STATS_TOKEN.
  def stats_token
    ENV["#{slug.tr('-', '_').upcase}_STATS_TOKEN"]
  end
end
