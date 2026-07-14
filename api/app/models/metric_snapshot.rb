class MetricSnapshot < ApplicationRecord
  ACTIVE_USERS = "active_users".freeze
  REGISTERED_USERS = "registered_users".freeze

  belongs_to :source

  validates :metric, presence: true
  validates :value, presence: true
  validates :captured_at, presence: true
end
