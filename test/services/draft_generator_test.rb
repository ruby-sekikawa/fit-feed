require "test_helper"

class DraftGeneratorTest < ActiveSupport::TestCase
  test "ダミー生成器で Draft を作成し Topic を drafting に進める" do
    topic = Topic.create!(title: "夏前のダイエット需要")

    drafts = DraftGenerator.call(topic, count: 3, backend: DraftGenerator::Dummy)

    assert_equal 3, drafts.size
    assert_equal 3, topic.drafts.count
    assert drafts.all? { |d| d.body.present? }
    assert topic.reload.drafting?
  end

  test "count で生成数を絞れる" do
    topic = Topic.create!(title: "テスト")
    drafts = DraftGenerator.call(topic, count: 2, backend: DraftGenerator::Dummy)
    assert_equal 2, drafts.size
  end

  test "backend はキーの有無で切り替わる" do
    original = ENV["ANTHROPIC_API_KEY"]
    begin
      ENV.delete("ANTHROPIC_API_KEY")
      assert_equal DraftGenerator::Dummy, DraftGenerator.backend

      ENV["ANTHROPIC_API_KEY"] = "sk-ant-test"
      assert_equal DraftGenerator::Claude, DraftGenerator.backend
    ensure
      if original.nil? then ENV.delete("ANTHROPIC_API_KEY") else ENV["ANTHROPIC_API_KEY"] = original end
    end
  end
end
