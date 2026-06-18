require "test_helper"

class DraftsControllerTest < ActionDispatch::IntegrationTest
  test "生成ボタンでドラフトが作られる（ダミー生成・キー無し環境）" do
    # テスト環境はキー未設定なのでダミー生成器が使われる
    topic = Topic.create!(title: "健康診断シーズン")

    assert_difference -> { topic.drafts.count }, 3 do
      post topic_drafts_path(topic)
    end
    assert_redirected_to topic
    assert topic.reload.drafting?
  end
end
