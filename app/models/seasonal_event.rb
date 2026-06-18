class SeasonalEvent < ApplicationRecord
  validates :name, presence: true, uniqueness: true
  validates :month, presence: true, inclusion: { in: 1..12 }
  validates :day, presence: true, inclusion: { in: 1..31 }
  validates :lead_time_days, presence: true,
                             numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  # 「もうすぐ来る」イベントを days_until の昇順で返す。
  # 全イベントの次回開催日は年をまたぐ計算が要るため、件数の少ないマスタは
  # SQLではなくRubyで判定する（明快さ優先）。
  def self.upcoming(from: Date.current)
    all.select { |event| event.notify?(from: from) }
       .sort_by { |event| event.days_until(from: from) }
  end

  # from を起点にした「次回の開催日」。今年分が未到来ならその日、過ぎていれば翌年。
  def next_occurrence(from: Date.current)
    this_year = build_date(from.year)
    this_year >= from ? this_year : build_date(from.year + 1)
  end

  # from から次回開催日までの日数（当日は 0）。
  def days_until(from: Date.current)
    (next_occurrence(from: from) - from).to_i
  end

  # リードタイム圏内（次回開催まで lead_time_days 以内）に入ったか。
  def notify?(from: Date.current)
    days_until(from: from) <= lead_time_days
  end

  private

  # month/day から指定年の Date を作る。2/30 のような不正日は月末に丸める。
  def build_date(year)
    Date.new(year, month, day)
  rescue Date::Error
    Date.new(year, month, -1)
  end
end
