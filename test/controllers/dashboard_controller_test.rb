require "test_helper"

class DashboardControllerTest < ActionDispatch::IntegrationTest
  test "root はダッシュボードを表示する" do
    get root_url
    assert_response :success
    assert_select "h1", "今日のネタ候補"
  end

  test "リードタイム圏内のイベントがカード表示される" do
    SeasonalEvent.delete_all
    SeasonalEvent.create!(name: "直近イベント", month: Date.current.month, day: Date.current.day,
                          lead_time_days: 7, recommended_tone: "テスト用トーン")

    get root_url
    assert_response :success
    assert_select ".card__name", "直近イベント"
    assert_select ".badge", /今日/
  end
end
