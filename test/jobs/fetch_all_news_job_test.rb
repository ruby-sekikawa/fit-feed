require "test_helper"

class FetchAllNewsJobTest < ActiveSupport::TestCase
  test "active なソースだけを取得し、新規件数の合計を返す" do
    active1 = NewsSource.create!(name: "A", feed_url: "https://example.com/a", active: true)
    active2 = NewsSource.create!(name: "B", feed_url: "https://example.com/b", active: true)
    NewsSource.create!(name: "停止中", feed_url: "https://example.com/c", active: false)

    # minitest 6 は mock/stub を廃止したため、特異メソッドを一時的に差し替えて検証する。
    fetched = []
    original = NewsFetcher.singleton_method(:call)
    NewsFetcher.define_singleton_method(:call) { |source, **_opts| fetched << source; 3 }
    begin
      total = FetchAllNewsJob.new.perform
      assert_equal 6, total, "3件 × active2ソース"
    ensure
      NewsFetcher.define_singleton_method(:call, original)
    end

    assert_equal [active1, active2].map(&:id).sort, fetched.map(&:id).sort
  end
end
