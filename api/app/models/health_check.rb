class HealthCheck < ApplicationRecord
  belongs_to :source

  validates :checked_at, presence: true
  validates :up, inclusion: { in: [ true, false ] }
end
