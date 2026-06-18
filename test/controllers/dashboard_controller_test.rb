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

  test "取得済みニュースが新着順で表示される" do
    source = NewsSource.create!(name: "テスト媒体", feed_url: "https://example.com/feed", category: "業界ニュース")
    source.news_items.create!(title: "古い記事", url: "https://example.com/old",
                              published_at: 3.days.ago, dedupe_key: "k-old")
    source.news_items.create!(title: "新しい記事", url: "https://example.com/new",
                              published_at: 1.hour.ago, dedupe_key: "k-new")

    get root_url
    assert_response :success
    assert_select ".card__link", text: "新しい記事"
    titles = css_select(".card__link").map(&:text)
    assert_equal ["新しい記事", "古い記事"], titles, "published_at 降順"
  end
end
