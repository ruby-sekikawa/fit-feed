require "test_helper"

class SeasonalEventTest < ActiveSupport::TestCase
  # 自動生成フィクスチャは使わないので、各テストで個別に作る。
  def setup
    SeasonalEvent.delete_all
  end

  test "next_occurrence は今年分が未到来ならその日を返す" do
    event = SeasonalEvent.new(name: "夏前", month: 6, day: 1, lead_time_days: 30)
    assert_equal Date.new(2026, 6, 1), event.next_occurrence(from: Date.new(2026, 1, 15))
  end

  test "next_occurrence は今年分を過ぎていれば翌年を返す" do
    event = SeasonalEvent.new(name: "新年", month: 1, day: 1, lead_time_days: 14)
    assert_equal Date.new(2027, 1, 1), event.next_occurrence(from: Date.new(2026, 6, 18))
  end

  test "days_until は当日なら0" do
    event = SeasonalEvent.new(name: "当日", month: 6, day: 18, lead_time_days: 7)
    assert_equal 0, event.days_until(from: Date.new(2026, 6, 18))
  end

  test "notify? はリードタイム圏内の境界を含む" do
    event = SeasonalEvent.new(name: "境界", month: 6, day: 18, lead_time_days: 7)
    assert event.notify?(from: Date.new(2026, 6, 11)), "ちょうど7日前は通知対象"
    assert_not event.notify?(from: Date.new(2026, 6, 10)), "8日前は対象外"
  end

  test "upcoming は通知対象のみを days_until 昇順で返す" do
    near = SeasonalEvent.create!(name: "近い", month: 6, day: 20, lead_time_days: 14)
    far  = SeasonalEvent.create!(name: "遠い", month: 8, day: 1,  lead_time_days: 3)
    SeasonalEvent.create!(name: "中間", month: 6, day: 25, lead_time_days: 14)

    from = Date.new(2026, 6, 18)
    result = SeasonalEvent.upcoming(from: from)

    assert_not_includes result, far, "リードタイム外は除外"
    assert_equal %w[近い 中間], result.map(&:name), "days_until 昇順"
  end
end
