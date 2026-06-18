class SeasonalEvent < ApplicationRecord
  validates :name, presence: true, uniqueness: true
  validates :month, presence: true, inclusion: { in: 1..12 }
  validates :day, presence: true, inclusion: { in: 1..31 }
  validates :lead_time_days, presence: true,
                             numericality: { only_integer: true, greater_than_or_equal_to: 0 }
end
