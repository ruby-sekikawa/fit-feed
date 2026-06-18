require "digest"

class NewsItem < ApplicationRecord
  belongs_to :news_source

  validates :title, presence: true
  validates :dedupe_key, presence: true, uniqueness: true

  scope :recent, -> { order(published_at: :desc) }

  # 重複除去キー。URLがあれば正規化したURL、無ければタイトルからハッシュを作る。
  # URLの正規化はクエリ・フラグメント・末尾スラッシュを落として表記揺れを吸収する。
  def self.dedupe_key_for(url:, title:)
    basis = normalize_url(url).presence || title.to_s.strip
    Digest::SHA256.hexdigest(basis)
  end

  def self.normalize_url(url)
    return "" if url.blank?

    uri = URI.parse(url.strip)
    host = uri.host&.downcase
    path = uri.path.to_s.chomp("/")
    [uri.scheme, "://", host, path].join
  rescue URI::InvalidURIError
    url.strip
  end
end
