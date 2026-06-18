require "test_helper"

class NewsFetcherTest < ActiveSupport::TestCase
  def setup
    @source = NewsSource.create!(name: "テスト", feed_url: "https://example.com/feed")
    @xml = file_fixture("sample_feed.xml").read
    @stub = ->(_url) { @xml }
  end

  test "フィードの記事を NewsItem として保存する" do
    created = NewsFetcher.call(@source, http_client: @stub)

    assert_equal 2, created
    assert_equal 2, @source.news_items.count
    item = @source.news_items.find_by(title: "夏に向けた筋トレ特集")
    assert_equal "https://example.com/news/1?utm_source=rss", item.url
    assert item.published_at.present?
  end

  test "再取得しても重複しない（冪等）" do
    NewsFetcher.call(@source, http_client: @stub)
    created_again = NewsFetcher.call(@source, http_client: @stub)

    assert_equal 0, created_again
    assert_equal 2, @source.news_items.count
  end

  test "取得後に last_fetched_at が更新される" do
    assert_nil @source.last_fetched_at
    NewsFetcher.call(@source, http_client: @stub)
    assert @source.reload.last_fetched_at.present?
  end

  test "取得失敗時は例外を飲み込み 0 を返す" do
    boom = ->(_url) { raise SocketError, "getaddrinfo failed" }
    assert_equal 0, NewsFetcher.call(@source, http_client: boom)
    assert_equal 0, @source.news_items.count
  end
end
