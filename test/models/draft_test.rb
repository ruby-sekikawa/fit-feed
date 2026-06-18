require "test_helper"

class DraftTest < ActiveSupport::TestCase
  test "x_intent_url は本文とハッシュタグをエンコードして載せる" do
    topic = Topic.create!(title: "ネタ")
    draft = topic.drafts.create!(body: "今日も一歩前へ", hashtags: "#アーバンフィット")

    url = draft.x_intent_url
    assert url.start_with?("https://twitter.com/intent/tweet?")
    assert_includes url, "text="
    # 本文とハッシュタグの両方が含まれる（URLエンコード後）
    assert_includes url, CGI.escape("今日も一歩前へ")
    assert_includes url, CGI.escape("#アーバンフィット")
  end

  test "hashtags が無くても本文だけでURLを作れる" do
    topic = Topic.create!(title: "ネタ")
    draft = topic.drafts.create!(body: "本文のみ")
    assert draft.x_intent_url.include?(CGI.escape("本文のみ"))
  end
end
