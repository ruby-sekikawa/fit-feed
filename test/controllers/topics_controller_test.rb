require "test_helper"

class TopicsControllerTest < ActionDispatch::IntegrationTest
  test "季節イベントからネタを作成して詳細へ遷移する" do
    event = SeasonalEvent.create!(name: "夏前のダイエット需要", month: 6, day: 1, lead_time_days: 30)

    assert_difference -> { Topic.count }, 1 do
      post topics_path, params: { source_type: "seasonal", source_id: event.id, title: event.name, tags: "季節" }
    end

    topic = Topic.last
    assert_equal "seasonal", topic.source_type
    assert_redirected_to topic
  end

  test "同じ由来は二重に作られない（冪等）" do
    event = SeasonalEvent.create!(name: "新年の目標", month: 1, day: 1, lead_time_days: 14)
    post topics_path, params: { source_type: "seasonal", source_id: event.id, title: event.name }
    assert_no_difference -> { Topic.count } do
      post topics_path, params: { source_type: "seasonal", source_id: event.id, title: event.name }
    end
  end

  test "詳細ページにドラフトとX投稿リンクが表示される" do
    topic = Topic.create!(title: "テストネタ")
    topic.drafts.create!(body: "本文", hashtags: "#tag")

    get topic_path(topic)
    assert_response :success
    assert_select ".draft__body", /本文/
    assert_select "a.btn--x[href*='twitter.com/intent/tweet']"
  end
end
