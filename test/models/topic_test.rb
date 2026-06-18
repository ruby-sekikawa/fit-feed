require "test_helper"

class TopicTest < ActiveSupport::TestCase
  test "from_source は同じ由来なら冪等に同一Topicを返す" do
    a = Topic.from_source(source_type: "news", source_id: 1, title: "記事A")
    b = Topic.from_source(source_type: "news", source_id: 1, title: "記事A(再)")

    assert_equal a.id, b.id
    assert_equal 1, Topic.count
    assert_equal "記事A", a.title, "既存があればタイトルは上書きしない"
  end

  test "status のデフォルトは candidate" do
    topic = Topic.create!(title: "ネタ")
    assert topic.candidate?
  end

  test "不正な source_type は弾く" do
    topic = Topic.new(title: "x", source_type: "invalid")
    assert_not topic.valid?
  end
end
