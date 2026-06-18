require "open-uri"

# 1つの NewsSource のフィードを取得し、NewsItem を dedupe_key で冪等に保存する。
# HTTP取得は差し替え可能（テストでは固定XMLを渡す）。
class NewsFetcher
  # 何件「新規」保存できたかを返す。
  def self.call(source, **opts)
    new(source, **opts).call
  end

  # http_client: feed_url を受け取り XML文字列を返す callable。
  def initialize(source, http_client: method(:fetch_via_http))
    @source = source
    @http_client = http_client
  end

  def call
    xml = @http_client.call(@source.feed_url)
    feed = Feedjira.parse(xml)

    created = feed.entries.count { |entry| save_entry(entry) }
    @source.update!(last_fetched_at: Time.current)
    created
  rescue => e
    # 1ソースの失敗で全体を止めない。ログに残して0件扱い。
    Rails.logger.error("[NewsFetcher] #{@source.name}(#{@source.feed_url}) 取得失敗: #{e.class} #{e.message}")
    0
  end

  private

  # 既存(dedupe_key一致)はスキップし、新規のときだけ作成して true を返す。
  def save_entry(entry)
    title = entry.title.to_s.strip
    url = entry.url.presence || entry.entry_id
    return false if title.blank?

    dedupe_key = NewsItem.dedupe_key_for(url: url, title: title)
    return false if @source.news_items.exists?(dedupe_key: dedupe_key)

    @source.news_items.create!(
      title: title,
      url: url,
      summary: (entry.summary.presence || entry.content).to_s,
      published_at: entry.published,
      dedupe_key: dedupe_key
    )
    true
  rescue ActiveRecord::RecordNotUnique
    # 別ソースが同一記事を先に保存した場合（dedupe_key はグローバルにunique）。
    false
  end

  def fetch_via_http(url)
    URI.parse(url).open(
      "User-Agent" => "fit-feed/0.1 (news fetcher)",
      read_timeout: 15,
      open_timeout: 10
    ).read
  end
end
